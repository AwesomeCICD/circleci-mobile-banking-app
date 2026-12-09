---
effort: high
max_runs: 3
---
# Build tool cache demo: iOS (Xcode compilation cache)

Repo: AwesomeCICD/circleci-mobile-banking-app. Leave the existing `validate-miniapp` jobs and workflow working.

## Context (read first)

- Full plan: `customers/empower/build-tool-cache-demo/PLAN.md` in https://github.com/AwesomeCICD/vijay-playground (read it with `gh api repos/AwesomeCICD/vijay-playground/contents/customers/empower/build-tool-cache-demo/PLAN.md --jq .content | base64 -d`).
- Build tool cache docs: https://circleci.com/docs/guides/optimize/build-tool-cache/ (Beta). Step syntax:
  `- with_tool_cache: { tool: gradle|xcode|bazel|turborepo, steps: [ ... ] }`, placed after `checkout`.
- Nothing Empower-specific may appear in this repo (no customer names). It is a generic CircleCI demo.
- CircleCI API: `$CIRCLE_TOKEN` is set. Use `Circle-Token: $CIRCLE_TOKEN` against https://circleci.com/api/v2 to find the pipeline for your pushed commit, its workflows, jobs, and durations; v1.1 `GET /project/gh/AwesomeCICD/<repo>/<job_number>` gives step output URLs for failures. Never print the token. Never commit step output URLs.
- Pushing your agent/ branch triggers CircleCI. After each push: wait for the pipeline, read failures, fix, push again. Run `circleci config validate .circleci/config.yml` before every push (the CLI is installed; if not, `curl -fLSs https://raw.githubusercontent.com/CircleCI-Public/circleci-cli/main/install.sh | DESTDIR=$HOME/.local/bin bash`).
- Commits are authored by the configured git identity. Do not add Co-Authored-By trailers.
- Measurements must come from real CircleCI job durations (API `started_at`/`stopped_at`, or Insights). Never present estimates as measurements.
- Do not trigger pipelines through the API, and do not rerun, cancel or approve workflows. Only push commits.


## Requirements

1. Add a local Swift package `BankingKit` (for example `ios/BankingKit/`) with several library targets that mirror the miniapp domain logic in `miniapps/*/src/lib` (currency, IBAN, fees, limits, transfers, payments, cards) plus XCTest targets. It must look like real banking code at the surface. It must be big enough that a clean `xcodebuild` build of the tests takes at least 3 minutes on `m4pro.medium`; generated bulk (for example many model and formatter types produced by a script committed under `scripts/`) is fine behind the real-looking modules. Tests must pass.
2. Wire it into the CI build: either an Xcode project/scheme that builds the package and its tests, or `xcodebuild -scheme <package scheme> -destination 'platform=iOS Simulator,...' test` directly against the package. Do not use Fastlane or `bundle install` in these jobs.
3. Use a macOS image with Xcode 26 or newer (the docs example uses `xcode: 27.1.0`; check https://circleci.com/docs/reference/configuration-reference/ or the Xcode image list for a valid version). `resource_class: m4pro.medium`.
4. Three jobs in one new workflow `build-tool-cache-demo`, all running the same build-for-testing and test command:
   - `test-ios-no-cache`: no caching.
   - `test-ios-save-cache`: `restore_cache`/`save_cache` of a fixed DerivedData path (`-derivedDataPath`), keyed on a checksum of the package sources' manifest plus branch, with fallbacks.
   - `test-ios-build-tool-cache`: `with_tool_cache: { tool: xcode, steps: [...] }`. Inside, strip the `unix://` prefix from `COMPILATION_CACHE_REMOTE_SERVICE_PATH` and pass it with the compilation cache build settings (`COMPILATION_CACHE_ENABLE_CACHING=YES`, `COMPILATION_CACHE_ENABLE_PLUGIN=YES`, `COMPILATION_CACHE_REMOTE_SERVICE_PATH=<path>`) to `xcodebuild`, exactly as the docs page shows. Read the docs page for the exact snippet.
   - `store_test_results` (convert xcresult to JUnit, for example with `xcbeautify --report junit` or `xcresulttool`) and print wall time of the xcodebuild step.
5. Budget: macOS minutes are expensive. At most 10 pushes that trigger the macOS workflow in total. Use path filtering only if it is simple; otherwise just be economical.
6. Demo scenario once all three pass: Run A (cold), Run B (empty commit), Run C (one-line change in one BankingKit source file). Record per-job durations in `RESULTS-build-tool-cache.md` (job, run A/B/C seconds, pipeline links, % vs no cache). Set expectations honestly: Xcode caches at the object level; the docs cite about 29% on WordPress-iOS.
7. Add a short "Build tool cache demo" section to README.md.

## Acceptance criteria

- [ ] BankingKit exists with real-looking modules and passing XCTests; a clean build takes at least 3 minutes on m4pro.medium (show the measured number).
- [ ] The three iOS jobs pass on CircleCI on the agent branch, on Xcode 26+.
- [ ] `validate-miniapp` still passes.
- [ ] Runs A, B, C completed and RESULTS-build-tool-cache.md has measured durations with pipeline links.
- [ ] README section added. No more than 10 macOS pushes used (state the count).
