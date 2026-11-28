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

## KYC test scripts fixed in this PR
The first KYC run of job 7 failed in 7 of 25 test files, all setup problems of the tests (nothing in the application):
- **Order:** the feature tests need the data `security_test.sql` and `kyc_flow_test.sql` add; the shared runner runs feature tests before `tests/*.sql` (the old local order, `tests/run_all.sh`, ran those two first). New fixtures `tests/setup/01_kyc_test_users.sql` (the test users, as ADMIN, with a lock shared with job 8's step 8.1) and `02_kyc_test_data.sql` (those two tests) run first.
- **Users:** `r99_requester_test`, `r105_request_stages_test` and `request_party_test` raise requests as `REQ1` / `REQ2` (REQUESTER role, no department); they now use `TKYC_REQ1` (Finance) and `TKYC_REQ2` (Procurement), the requesting users of `db/admin/test-users.sql`.
- **Roles:** `TKYC_REQ1` / `TKYC_REQ2` got no department because the roles `REQUESTING_ENTITY_1` / `_2` do not exist on a database that never ran the QD script (`db/scripts/admin/qd-users-and-roles`, run by hand once per environment). `db/admin/test-users.sql` now registers them first, through COMMON's routines (idempotent).
- **`request_party_test`:** follows KYC 99 to 105 (department ID instead of 'FINANCE', requesting country, justification and e-mail / phone optional, no duplicate check on the request form (KYC 100 / 105), the KYC 105 stages: Submitted after submit and after the answer, KYC Not Required when closed without a case).
- Step 7.2 prints the whole output of the fixtures and of the first failing test files.
- `checks/run.sh` unchanged; `db/run.sh` step 8.1 takes the same lock as the fixture.
