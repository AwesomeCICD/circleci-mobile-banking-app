# Progress

## Acceptance criteria

- [ ] BankingKit exists with real-looking modules and passing XCTests; a clean build takes at least 3 minutes on m4pro.medium (show the measured number).
- [ ] The three iOS jobs pass on CircleCI on the agent branch, on Xcode 26+.
- [ ] `validate-miniapp` still passes.
- [ ] Runs A, B, C completed and RESULTS-build-tool-cache.md has measured durations with pipeline links.
- [ ] README section added. No more than 10 macOS pushes used (state the count).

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

## Log

- Push 1 (6ee39d3, pipeline 65): iOS jobs green; no-cache build-for-testing 58s (too small); validate-miniapp red (Trivy).
- macOS pushes used: 1
