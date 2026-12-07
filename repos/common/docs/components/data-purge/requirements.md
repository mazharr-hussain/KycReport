# Data Purge - requirements (COMMON)

Functional requirements of the component. Source of truth: this file (changed in the same PR as the code).

## Data Purge

- **Purpose:** reset a test environment by deleting one application's transaction data held by COMMON.
- **What it does:** deletes, for one application only, its information requests with rounds and communications, notifications, approval transactions and steps, the documents attached to the records the caller names, the audit rows of the tables the caller names, and ends its open workflows and tasks. Setup data, users and other applications' rows are never touched.
- **Why:** test environments need to be emptied before sample data is loaded; the application must not delete COMMON rows itself.

* **How it works:** only the database user ADMIN may call it, with the text `DELETE ALL <APPLICATION CODE> DATA`. A dry run (default) shows the rows per step and rolls back; a real run commits.
* **How it's built:** *Custom:* `XXFND_PURGE_PKG`. No screen, no table.

- **Guards:** only the database user ADMIN; the confirm text; and the setting **Allow data purge** (Lookups, type Data Tools Settings), which is **off** until an administrator enables it. Messages come from the message catalogue.
- **Authorised run (COMMON 139, #333):** besides the database user ADMIN, the purge accepts a run authorised by the Data Tools page (page 178, privilege Data Tools - Manage), which queues the run and runs it in a job. The confirmation text and the setting Allow data purge still apply.

## Change - Run log (COMMON 142, #375)

- The purge writes its progress to the run log (`XXFND_UTIL_PKG.LOG`) instead of DBMS_OUTPUT; the Data Tools run shows it.
- Its COMMIT / ROLLBACK stay by design (the application's purge and this one are kept or rolled back together).
