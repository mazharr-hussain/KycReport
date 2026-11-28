# KYC 108 - KYC deploys through the shared pipeline

On top of KYC 107 (and COMMON 131). A check, not a feature: nothing changes for the users.

| Issue | Change |
|---|---|
| I-107 (#290) | A comment-only edit in `XXCMP_REQUEST_PKG` (spec), so the pipeline runs KYC through jobs 3 to 8 for the first time: DB setup, the prerequisite check (COMMON installed, KYC registered in it), quick check, fresh install, upgrade test, DB tests and the browser test. |

## Database
No table, column or seed change. The package is recompiled.

## Tests
None added: the existing KYC tests run in job 7. A failure is a pipeline gap for KYC and is fixed in the next push.

## Pipeline gap found and fixed in this PR
Step 1.1 (self-tests and dry run) inherited `APP_DIR=repos/kyc` and looked for a built KYC application in its COMMON fixture. They now run without `APP_DIR` (`checks/run.sh`).
