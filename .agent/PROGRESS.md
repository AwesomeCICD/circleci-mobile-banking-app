# Progress

## Acceptance criteria

- [x] BankingKit exists with real-looking modules and passing XCTests; a clean build takes at least 3 minutes on m4pro.medium (show the measured number).
  Clean `xcodebuild build-for-testing` in `test-ios-no-cache`: **281s** in Run A (pipeline 66), and 267s / 234s in Runs B and C. 990 XCTests pass in every job.
- [x] The three iOS jobs pass on CircleCI on the agent branch, on Xcode 26+.
  Xcode 27.1 (27A9275), `m4pro.medium`. All three jobs green in pipelines 66, 67 and 68.
- [x] `validate-miniapp` still passes.
  Payments and Transfers green in pipelines 66, 67 and 68, after the Trivy override fix (they were red in 65 because of new CVEs, see Decisions).
- [x] Runs A, B, C completed and RESULTS-build-tool-cache.md has measured durations with pipeline links.
  A = pipeline 66, B = 67, C = 68.
- [x] README section added. No more than 10 macOS pushes used (state the count).
  **5 macOS pushes**: 65, 66, 67 and 68 by the original run, plus 69 from the review fix (test for `DailyLimit.isExhausted`). The docs commits use `[skip ci]`.

## Decisions

- Xcode image `27.1.0` (the docs example; listed as supported on m4pro.medium, macOS 26.6.2).
- No Co-Authored-By trailers on commits: TASK.md explicitly says not to add them.
- Pipeline 65 (first macOS push, 6ee39d3) went green on all three iOS jobs, but build-for-testing took only
  58s clean (no-cache job), short of the 3-minute target. Resizing: generated types now carry audit-trail
  (`changes(from:)`), redaction, copy-modifier, sort and aggregate members (1.55x compile cost per type,
  measured on one module locally), six more domain modules (LoanServicing, TreasuryOperations, Onboarding,
  NotificationCenter, DisputeManagement, BillPay) and 400 types per module (5,600 total vs 2,000). Target is
  about 4x the compile work, so roughly 230s+ on CI.
- `validate-miniapp` failed in pipeline 65 because of new Trivy findings in transitive deps (cross-spawn 7.0.6,
  ws 6.2.4 / 7.5.11), not because of this branch. Fixed the same way as the earlier joi bump: npm `overrides`
  in both mini-apps (cross-spawn 7.1.2, ws 6.2.7, ws 7.5.14). Verified locally: npm ci, lint, jest, Trivy
  HIGH/CRITICAL exit 0, iOS bundle.
- Run C's one-line change is a small public API addition (`DailyLimit.isExhausted`), not a comment edit. A real edit is a more honest test, and an interface change also forces dependent modules to recompile.
- The final docs-only commit uses `[skip ci]` so the runner's push does not spend a fifth macOS run.
- Open issue: `.agent/TASK.md` was committed by the runner and names the customer in its context links. I left it alone because it is runner input, but drop `.agent/` before merging so no customer name lands on `main`. Nothing else in the repo mentions the customer (checked with `git grep -i`).

## Log

- Push 1 (6ee39d3, pipeline 65): iOS jobs green; no-cache build-for-testing 58s (too small); validate-miniapp red (Trivy).
- Push 2 (7423bd8, pipeline 66) = Run A, cold, epoch 2: all green. build-for-testing no-cache 281s, save-cache 260s, build-tool-cache 292s. Local Linux calibration beforehand: swift build 2940s vs 677s baseline, 990 tests pass.
- Push 3 (5893a50, pipeline 67) = Run B, empty commit: build-tool-cache build-for-testing 71s vs 267s no-cache. save-cache 228s (exact-key restore, but most of the package still rebuilt).
- Push 4 (a0e1629, pipeline 68) = Run C, added `DailyLimit.isExhausted` in Limits.swift: build-tool-cache 76s vs 234s no-cache. save-cache 198s.
- Wrote RESULTS-build-tool-cache.md and added the headline numbers to the README section.
- macOS pushes used: 4
- Review: checked the task, the config against the docs snippet (matches), job durations in RESULTS against the API for pipelines 66-68 (match within 1s), and that both workflows are green there.
- Review fix (eb84791, pipeline 69): Run C added the public `DailyLimit.isExhausted` with no test. Added `testIsExhaustedOnlyOnceNothingRemains` to LimitsTests. Pipeline 69: all three iOS jobs and validate-miniapp green, 991 tests pass in each iOS job, including the new one. macOS pushes used: 5 of 10.
