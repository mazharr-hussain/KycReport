# COMMON 149 - Master-data forms: one set of buttons, Submit

Fixes #420 (I-415). The KYC forms follow in KYC 122 (#419).

## What changes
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
