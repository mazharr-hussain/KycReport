# COMMON 149 - Master-data forms: one set of buttons, Submit

Fixes #420 (I-415), #424 (I-418), #423 (I-417), #422 (I-416), #426 (I-419) and #414 (I-410). The KYC forms follow in KYC 122 (#419).

## #424 (I-418) - stale KYC page registrations stop the import
New step `42-feature-structure/00a-stale-page-registrations.sql`, run before steps 01 - 09: page registrations of another
application (KYC pages 41, 44, 45, 105 - 113, 150 - 153, 180 - 182, 10020 - 10023) on the retired COMMON features are
removed. They are stale (these pages are not in the application) and kept the retired features alive, so steps 05 - 09 stopped
with ORA-20196 "still used by the application's data" and ORA-20187 "Feature page COMMON / 41 is not registered". COMMON's own
page rows are not touched; a re-run deletes nothing. Test r145 checks that none is left.

## #414 (I-410) - Maintenance task `cleanup-releases`
New task in `maintenance.yml` (by hand only) and script `deployment/release/cleanup_releases.sh`: deletes old GitHub Releases, draft and
published. Dry run is the default (it only lists). Inputs: application (all / COMMON / KYC), status (draft / published / both), keep
the newest N per application (default 1, never deleted), older than N days, "yes, delete published releases" (without it only drafts
go), "delete tags" (the tag is kept by default). Nothing is deleted while the pipeline or after-merge workflow is running. A deleted
release and its files cannot be restored. Pipeline step 1.1 (actionlint, shellcheck) checks the files.

## #422 (I-416) - Add Documents: dates only when the category needs them
By default the dialog has only Category and Files. Issue Date shows for a category that expires or has a maximum age; Expiry
Date for a category that expires. New `XXFND_ATTACH_PKG.DATE_CATEGORIES`; two hidden items hold the category codes and two
dynamic actions on Category show or hide the dates.

## #426 (I-419) - module cards that do not open
Most likely the same cause as #424 (the restructure stopped partway, so the module folders were missing): check after importing
`common-149`. Page 100 now says "No screen of this module is available to you yet. Ask an administrator." when a card finds no
folder, instead of silently showing the list again.

## #423 (I-417) - Add Documents: empty Category list for an ordinary user
Inside COMMON a user who is not an administrator reads the setup rows of an application only through a privilege of the page's
feature, so the KYC categories were hidden from a normal KYC user in the Add Documents dialog (page 49). New routines in
`XXFND_ATTACH_PKG`: `PAGE_ACCESS` (a role of the user has a privilege of the calling page's feature; a page with no feature has
no role rule) and `CATEGORIES_FOR` (the categories the page allows: the application's own and COMMON's when access, else COMMON's
shared only; read as COMMON). Page 49 takes its list from it; with no category it shows a message and no Add button. Documents
follow the record: no separate documents privilege. New types `XXFND_CATEGORY_ROW` / `XXFND_CATEGORY_TAB`.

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
