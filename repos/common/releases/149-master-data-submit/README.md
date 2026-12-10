# COMMON 149 - Master-data forms: one set of buttons, Submit

Fixes #420 (I-415) and #424 (I-418). The KYC forms follow in KYC 122 (#419).

## #424 (I-418) - stale KYC page registrations stop the import
New step `42-feature-structure/00a-stale-page-registrations.sql`, run before steps 01 - 09: page registrations of another
application (KYC pages 41, 44, 45, 105 - 113, 150 - 153, 180 - 182, 10020 - 10023) on the retired COMMON features are
removed. They are stale (these pages are not in the application) and kept the retired features alive, so steps 05 - 09 stopped
with ORA-20196 "still used by the application's data" and ORA-20187 "Feature page COMMON / 41 is not registered". COMMON's own
page rows are not touched; a re-run deletes nothing. Test r145 checks that none is left.

## #420 (I-415) - master-data forms: what changes
- Buttons by status (new/draft: Save as Draft + Submit; rejected: Save as Draft + Resubmit; pending: none; approved: Save).
  Delete only for draft or rejected.
- Submit: approval on -> pending approval and the CONFIG_CHANGE workflow; approval off (table flag N, or the application's
  CONFIG_CHANGE workflow switched off in the Process Catalogue) -> approved at once, no task.
- COMMON page 123 (Integration Purpose) uses the new buttons.

## Files
- `features/workflow/db/package_specs/xxfnd_approval_pkg.pks`, `package_bodies/xxfnd_approval_pkg.pkb`: `ACTION_ALLOWED`, `ASSERT_ACTION`, `SAVE_DRAFT`, `SUBMIT_CHANGE`, `APPLY_RULES` (optional table name).
- `features/integrations/db/triggers/xxfnd_int_purposes_mc.sql` passes the table name.
- `features/integrations/pages/p00123-integration-purpose.apx`.
- `tests/r149_master_data_submit_test.sql`; requirements of workflow and integrations.

## Install / upgrade
No new object and no data change: the two package files and the trigger are re-created (idempotent). Existing triggers of
applications that do not pass the table name behave as before.

## Not in this release
The browser flow of the buttons (Submit with approval on, which starts the workflow) needs an APEX session: checked in the
pipeline's browser job; the DB test covers the routines and the approval-off path.
