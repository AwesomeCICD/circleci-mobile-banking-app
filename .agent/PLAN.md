# Plan: Build tool cache demo (iOS, Xcode compilation cache)

## AC1: BankingKit with real-looking modules, passing XCTests, clean build >= 3 min on m4pro.medium
1. Create `ios/BankingKit/Package.swift` (swift-tools 6.x, iOS 17+/macOS 14+) with library targets
   `BankingCore` (Money/Currency), `IBAN`, `Fees`, `Limits`, `Transfers`, `Payments`, `Cards`,
   mirroring `miniapps/*/src/lib/*.js` 1:1 in behaviour, plus one XCTest target per module.
2. Add generated bulk targets (`BankingModels*` catalogues of ledger/product/formatter types with
   Codable/Hashable conformances) produced by a committed generator `scripts/generate-bankingkit.py`
   with a size knob, so the build can be resized in one commit.
3. Verify locally in a `swift:6.x` Docker container (`swift build --build-tests`, `swift test`) and
   time it, to calibrate before spending macOS minutes.
4. Measure the clean build on CI (no-cache job's build-for-testing step) and record it.

## AC2: three iOS jobs pass on CircleCI on Xcode 26+
1. `scripts/ios-build-test.sh`: picks an available iPhone simulator, runs
   `xcodebuild build-for-testing` + `test-without-building` on scheme `BankingKit-Package` with a fixed
   `-derivedDataPath`, prints wall time of each xcodebuild step, converts the log to JUnit.
   Extra build settings come from `$XCODEBUILD_EXTRA_SETTINGS`-style args so all jobs run the same command.
2. `.circleci/config.yml`: `macos: xcode: 27.1.0`, `resource_class: m4pro.medium`, jobs
   `test-ios-no-cache`, `test-ios-save-cache` (DerivedData restore/save keyed on
   `Package.swift` checksum + branch, with fallbacks), `test-ios-build-tool-cache`
   (`with_tool_cache: {tool: xcode}` with the docs snippet's settings and stripped socket path),
   all with `store_test_results`. New workflow `build-tool-cache-demo`.
3. `circleci config validate` before every push; push, poll API, fix failures.

## AC3: validate-miniapp still passes
- Do not touch the `validate-miniapp` job or `mobile-banking-pipeline` workflow; confirm green via API.

## AC4: Runs A, B, C and RESULTS-build-tool-cache.md
- A: cold (bump a cache epoch so save_cache keys and compiler cache keys are all fresh).
- B: empty commit. C: one-line change in one BankingKit source file.
- Pull job durations (started_at/stopped_at) and xcodebuild step times from the API; write
  `RESULTS-build-tool-cache.md` with pipeline links and % vs no cache. Commit with `[skip ci]`.

## AC5: README section, <= 10 macOS pushes
- Add "Build tool cache demo" section to README.md. Count every push that triggered the macOS
  workflow in PROGRESS.md; doc-only commits use `[skip ci]`.
