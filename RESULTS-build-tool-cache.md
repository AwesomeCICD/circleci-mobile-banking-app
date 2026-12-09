# Build tool cache demo: results (iOS, Xcode compilation cache)

Workflow `build-tool-cache-demo` on branch `agent/build-tool-cache`. Every job runs on
`macos` / Xcode 27.1 (build 27A9275) / `m4pro.medium` and runs the same
`scripts/ios-build-test.sh`: `xcodebuild build-for-testing`, then `test-without-building`
(990 XCTest cases) on the `BankingKit-Package` scheme of `ios/BankingKit`. The jobs differ
only in caching.

All numbers come from the CircleCI API. Job duration is `stopped_at - started_at` (API v2).
Build-for-testing is the wall time the script prints for that xcodebuild invocation. Nothing
here is an estimate.

## Runs

| Run | What changed | Pipeline |
|---|---|---|
| A (cold) | BankingKit grown to 5,600 generated types and `ios-cache-epoch` bumped to `2`, so every cache key was new. No DerivedData cache existed for the save_cache job, and the compilation cache had no entries for these inputs. | [66](https://app.circleci.com/pipelines/gh/AwesomeCICD/circleci-mobile-banking-app/66) (`7423bd8`) |
| B (empty commit) | `git commit --allow-empty` | [67](https://app.circleci.com/pipelines/gh/AwesomeCICD/circleci-mobile-banking-app/67) (`5893a50`) |
| C (one-line change) | Added `DailyLimit.isExhausted` to `Sources/Limits/Limits.swift`. This is a public API change, so dependent modules (Transfers, RiskScoring, ...) see a new `Limits` interface. | [68](https://app.circleci.com/pipelines/gh/AwesomeCICD/circleci-mobile-banking-app/68) (`a0e1629`) |

## Job duration (seconds, whole job)

| Job | Run A | Run B | Run C | vs no cache: A / B / C |
|---|---:|---:|---:|---|
| `test-ios-no-cache` | 385 | 388 | 333 | (baseline) |
| `test-ios-save-cache` | 374 | 351 | 325 | -2.9% / -9.5% / -2.4% |
| `test-ios-build-tool-cache` | 409 | 164 | 181 | +6.2% / **-57.7%** / **-45.6%** |

## `xcodebuild build-for-testing` wall time (seconds)

| Job | Run A | Run B | Run C | vs no cache: A / B / C |
|---|---:|---:|---:|---|
| `test-ios-no-cache` | 281 | 267 | 234 | (baseline) |
| `test-ios-save-cache` | 260 | 228 | 198 | -7.5% / -14.6% / -15.4% |
| `test-ios-build-tool-cache` | 292 | 71 | 76 | +3.9% / **-73.4%** / **-67.5%** |

The clean build on `m4pro.medium` (no-cache job) took 234-281s across the three runs, above
the 3-minute target. The earlier pre-resize build in
[pipeline 65](https://app.circleci.com/pipelines/gh/AwesomeCICD/circleci-mobile-banking-app/65)
took 58s.

`test-without-building` (simulator boot plus 990 tests) took 75-105s in every job and run.
No cache can speed it up, so it caps the whole-job saving.

## What the numbers say

- **Cold (A):** caching does not help on a cold run, and the build-tool-cache job pays a small
  cost to fill the cache (+11s build, +24s job). save_cache also spends 13s uploading a
  1.2 GiB DerivedData archive. The three jobs land within the normal spread between runners.
- **Warm, nothing changed (B):** the compilation cache serves almost every Swift/Clang compile
  job, and build-for-testing drops from 267s to 71s. The DerivedData cache restored on an
  exact key (21s to extract), but xcodebuild still recompiled most of the package. The most
  likely cause: a fresh `checkout` gives every source file a new mtime, and Xcode's
  incremental build treats those files as changed. (The logs don't prove this cause.) Restoring DerivedData into a fresh checkout is a weak strategy for
  Xcode, while the compilation cache keys on file content and is unaffected.
- **One-line change (C):** the edit changes the `Limits` module interface, so Limits and its
  dependents need new compiler outputs. Everything else hits the cache: build-for-testing
  takes 76s against 234s with no cache.

## Setting expectations

These runs are close to the best case for an object-level cache: identical (B) or nearly
identical (C) inputs, a package with no third-party dependencies, and nothing else in the job
but the build and the tests. The CircleCI docs cite about **29%** off median clean-build time
on WordPress-iOS. That is a realistic figure for a large real-world app, where more of each
build is linking, asset processing, script phases and dependency resolution that the Xcode
compilation cache does not cover. It is also a median across real commits, not best-case
reruns. Xcode caches individual compiler outputs, not whole tasks like Gradle or Bazel. Use
the numbers above as a demonstration that the mechanism works, not as a promise for every
codebase.

No-cache durations also vary by about 15% between runs (234-281s build-for-testing), so treat
single-run differences below that as noise.

## Reproduce

1. Bump `ios-cache-epoch` in `.circleci/config.yml` and push (Run A, cold).
2. `git commit --allow-empty -m "Run B"` and push.
3. Change one line in a file under `ios/BankingKit/Sources/` and push (Run C).
4. Compare job durations in the workflow view or Insights, or read the
   `build-for-testing wall time` line each job prints.
