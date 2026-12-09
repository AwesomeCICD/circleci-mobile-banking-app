#!/usr/bin/env bash
# Builds and tests the BankingKit Swift package on an iOS simulator with xcodebuild.
#
# Every iOS job in .circleci/config.yml runs this same script, so the only difference
# between them is the caching around it. Extra arguments are passed straight to
# `xcodebuild build-for-testing` as build settings (the build tool cache job uses this
# to point the compilation cache at the CircleCI cache server).
#
#   scripts/ios-build-test.sh [SETTING=value ...]
#
# Environment:
#   DERIVED_DATA_PATH   fixed DerivedData location (default: ~/bankingkit-derived-data)
#   RESULTS_DIR         logs, xcresult and JUnit output (default: ./test-results)
#   CACHE_EPOCH         folded into OTHER_SWIFT_FLAGS; bump it to force a cold build
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
DERIVED_DATA="${DERIVED_DATA_PATH:-$HOME/bankingkit-derived-data}"
RESULTS="${RESULTS_DIR:-$ROOT/test-results}"
mkdir -p "$RESULTS/junit" "$RESULTS/logs"

udid="$(xcrun simctl list devices available -j | python3 "$ROOT/scripts/pick-simulator.py")"
echo "Simulator: $udid"
xcodebuild -version

cd "$ROOT/ios/BankingKit"

# Xcode generates a "<Package>-Package" scheme covering every target and test target
# when a package has several products; fall back to the package-named scheme otherwise.
SCHEME="$(xcodebuild -list -json 2>/dev/null | python3 -c '
import json, sys
schemes = json.load(sys.stdin).get("workspace", {}).get("schemes", [])
print("BankingKit-Package" if "BankingKit-Package" in schemes or not schemes else "BankingKit")
')" || SCHEME="BankingKit-Package"
echo "Scheme: $SCHEME"

run_xcodebuild() {
  # $1 = log name; rest = xcodebuild args. Full output goes to a log file (stored as an
  # artifact); errors and the tail are printed if the step fails.
  local name="$1"; shift
  local log="$RESULTS/logs/$name.log"
  local start end status=0
  start=$(date +%s)
  xcodebuild "$@" >"$log" 2>&1 || status=$?
  end=$(date +%s)
  echo "$name wall time: $((end - start))s"
  echo "$name=$((end - start))" >>"$RESULTS/timings.txt"
  if [ "$status" -ne 0 ]; then
    echo "xcodebuild $name failed (exit $status). Errors:"
    grep -E "error:|failed|FAILED" "$log" | head -100 || true
    echo "--- last 80 lines of $log ---"
    tail -80 "$log"
  fi
  return "$status"
}

total_start=$(date +%s)

run_xcodebuild build-for-testing \
  build-for-testing \
  -scheme "$SCHEME" \
  -destination "id=$udid" \
  -derivedDataPath "$DERIVED_DATA" \
  OTHER_SWIFT_FLAGS="\$(inherited) -DBANKINGKIT_CACHE_EPOCH_${CACHE_EPOCH:-0}" \
  "$@"

test_status=0
rm -rf "$RESULTS/BankingKit.xcresult"
run_xcodebuild test-without-building \
  test-without-building \
  -scheme "$SCHEME" \
  -destination "id=$udid" \
  -derivedDataPath "$DERIVED_DATA" \
  -resultBundlePath "$RESULTS/BankingKit.xcresult" || test_status=$?

python3 "$ROOT/scripts/xcresult-to-junit.py" \
  "$RESULTS/BankingKit.xcresult" "$RESULTS/logs/test-without-building.log" \
  "$RESULTS/junit/BankingKit.xml" || true

echo "xcodebuild total wall time: $(( $(date +%s) - total_start ))s"
cat "$RESULTS/timings.txt"
exit "$test_status"
