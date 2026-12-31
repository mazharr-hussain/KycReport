# Platform - requirements (COMMON)

Functional requirements of the component. Source of truth: this file (changed in the same PR as the code); the
application summary is `repos/common/docs/README.md`.

## Platform activity

- **Purpose:** how every application is used and performs.
- **What it does:** page views, top users, errors and page performance from the APEX activity log, for IT.
- **Why:** one activity view for all applications.

* **How it works:** reads the APEX workspace activity log for every registered application.
* **How it's built:** *APEX:* `APEX_WORKSPACE_ACTIVITY_LOG`, reports. *Custom:* none.

- **DB objects:** *Own:* none. *Uses:* XXFND\_APPLICATIONS.

* **Shared components:** Authorizations: page-view; Breadcrumb: breadcrumb; Lists: administration; Page groups: administration.

## Data model (from the former data model component)

- **Purpose:** live documentation of every application's database objects.
- **What it does:** lists an application's tables, views, packages, types, sequences and triggers; shows one object in full, including what it uses and what uses it; draws the entity-relationship diagram.
- **Why:** an always-current data model, without exports or diagram tools.

* **How it works:** reads the database dictionary live for each application's object prefix and draws the diagram from foreign keys.
* **How it's built:** *APEX:* classic and interactive reports, Mermaid static file for the diagram. *Custom:* `XXFND_DATA_MODEL_PKG`, 2 tables, dictionary views.

- **DB objects:** *Own:* Tables: XXFND\_DM\_APP\_SCOPES, XXFND\_DM\_TABLE\_GROUPS; Packages: XXFND\_DATA\_MODEL\_PKG. *Uses:* the database dictionary.

* **Shared components:** Authorizations: page-manage, page-view; Breadcrumb: breadcrumb; Lists: administration; Page groups: administration; Static files: mermaid.

## Data Tools (from the former data tools component)

- **Purpose:** run an application's data tools (delete its test data, create sample data) from the COMMON app, safely and traceably.
- **What it does:** page 178 (Platform > Data Tools). The administrator chooses an application and one of its registered tools, the mode (dry run or run for real), options and the confirmation text. The run is checked, queued and run by a job outside the page; the Runs list shows each run (who, when, status) and its output.
- **Why:** test environments are reset and filled without SQL access, and no run happens by accident.

* **Guards:** privilege Platform - Manage; the confirmation text of the tool (for example DELETE ALL KYC DATA); the setting the tool needs enabled (Allow data purge, Allow sample data - Lookups, Data Tools Settings; off until an administrator enables them); one run per application at a time. The purge also accepts only ADMIN or a run authorised by this page.
* **Registration:** an application registers its own tools (call block, confirm text, setting, whether a dry run exists); COMMON never names an application's package. KYC registers Purge and Sample Data.
* **How it's built:** *APEX:* one page (select lists, a classic report, a read-only text area). *Custom:* `XXFND_DATA_TOOL_PKG`, 2 tables (`XXFND_DATA_TOOLS`, `XXFND_DATA_TOOL_RUNS`), a scheduler job per run.

- **DB objects:** *Own:* Tables: XXFND\_DATA\_TOOLS, XXFND\_DATA\_TOOL\_RUNS; Packages: XXFND\_DATA\_TOOL\_PKG. *Uses:* XXFND\_APPLICATIONS, XXFND\_LOOKUP\_VALUES, XXFND\_PRIVILEGE\_PKG, XXFND\_ERROR\_PKG.

## Data Purge (from the former data purge component)

- **Purpose:** reset a test environment by deleting one application's transaction data held by COMMON.
- **What it does:** deletes, for one application only, its information requests with rounds and communications, notifications, approval transactions and steps, the documents attached to the records the caller names, the audit rows of the tables the caller names, and ends its open workflows and tasks. Setup data, users and other applications' rows are never touched.
- **Why:** test environments need to be emptied before sample data is loaded; the application must not delete COMMON rows itself.

* **How it works:** only the database user ADMIN may call it, with the text `DELETE ALL <APPLICATION CODE> DATA`. A dry run (default) shows the rows per step and rolls back; a real run commits.
* **How it's built:** *Custom:* `XXFND_PURGE_PKG`. No screen, no table.

- **Guards:** only the database user ADMIN; the confirm text; and the setting **Allow data purge** (Lookups, type Data Tools Settings), which is **off** until an administrator enables it. Messages come from the message catalogue.
- **Authorised run (COMMON 139, #333):** besides the database user ADMIN, the purge accepts a run authorised by the Data Tools page (page 178, privilege Platform - Manage), which queues the run and runs it in a job. The confirmation text and the setting Allow data purge still apply.

## Audit log (from the former audit log component)

- **Purpose:** who changed what and when.
- **What it does:** shows the change history of audited tables.
- **Why:** one audit trail for every application.

* **How it works:** triggers on audited tables write each change (who, when, old and new value).
* **How it's built:** *APEX:* interactive report. *Custom:* `XXFND_AUDIT_PKG`, generated audit triggers, 1 table.

- **DB objects:** *Own:* Tables: XXFND\_AUDIT\_LOG; Packages: XXFND\_AUDIT\_PKG.

* **Shared components:** Authorizations: page-view; Breadcrumb: breadcrumb; Lists: administration; Page groups: administration.

## Retention (from the former retention component)

- **Purpose:** how long records and documents are kept.
- **What it does:** a placeholder for now; retention policies (review stage, then archive or delete, with reminders) come later. Page 112 shows a message only (since release 81); the policy form (page 113) was removed in COMMON 145 because nothing opened it.
- **Why:** one retention rule set for every application.

* **How it works:** not active yet; the screen shows a message and the package changes nothing.
* **How it's built:** *APEX:* form pages. *Custom:* `XXFND_RETENTION_PKG` (stub), 1 table.

- **DB objects:** *Own:* Tables: XXFND\_RETENTION\_POLICIES; Packages: XXFND\_RETENTION\_PKG. *Uses:* XXFND\_SETUP\_TABLES\_V.

* **Shared components:** App items: G\_ADMIN\_APP, G\_ADMIN\_LOCK; Authorizations: page-create, page-manage, page-submit, page-view; Breadcrumb: breadcrumb; LOVs: lov-applications, lov-jurisdiction, lov-retention-action; Lists: administration; Page groups: administration.

## Change - Cleanup done (COMMON 108 / KYC 101) [data model]

- Removed: authorization `admin-app`, LOV `lov-dff-columns`, table `XXFND_TRANSMISSIONS` (dropped on a database only while it is empty), and the 5 wrapper routines (the install calls `XXFND_SCHEMA_PKG` directly).
- Kept: `XXFND_INTEGRATION_CHANGES_V` is used (read through the configuration tables). `XXFND_DOCUMENT_VERSIONS_V` and `XXFND_QA_HISTORY_V` are kept as application-facing views.
- Page 116 (Notification Delivery) uses the shared LOVs `ENABLED_APPLICATIONS` and `NOTIFICATION_TEMPLATES`.
- COMMON no longer names KYC: the party-details access rule moved to the KYC party package, there is no `KYC` fallback for upload limits, KYC lookups are registered by KYC only, the KYC-dependent tests moved to KYC, and the comments use generic examples.
- Lists, LOVs and authorizations are one file per component.

## Change - Shared application list (COMMON 123) [data model]

- Data Model (page 175) and Data Model Diagram (page 177) share the LOV `DM_APPLICATIONS` instead of the same query on each page (I-3B2). The other repeated page lists (setup columns, applications with different filters) each depend on their own page's fields, so they stay on their pages.

## Change - Run log (COMMON 142, #375) [data tools]

- A tool writes its progress with `XXFND_UTIL_PKG.LOG`; the run keeps that text (Runs list, output). DBMS_OUTPUT is no longer read.
- The run's status rows are saved on their own (autonomous), and the tool runs in one transaction of its own: saved when it ends, rolled back when it fails.

## Change - Page error fixed (COMMON 144, #387) [data tools]

- Choosing an application and a tool no longer fails: the Dry run and Options items are shown by SQL conditions.

## Change - Run log (COMMON 142, #375) [data purge]

- The purge writes its progress to the run log (`XXFND_UTIL_PKG.LOG`) instead of DBMS_OUTPUT; the Data Tools run shows it.
- Its COMMIT / ROLLBACK stay by design (the application's purge and this one are kept or rolled back together).

## Change - Feature structure (COMMON 145, #400)

- Platform Activity, Data Model, Data Tools, Data Purge, Audit Log and Retention are one feature, Platform: pages 170, 175 - 178, 111 and 112, the data model, data tool, purge, audit and retention packages and their tables. No page number, name or alias changed except as listed below.
- Removed: page 113 (Retention Policy) and the LOV `retention-action` (only that page used them; it was unreachable since release 81). The LOV `jurisdiction` is kept (KYC's mandatory-document rule uses it; it moves to Reference Data with the lookups).
- One privilege set (code `PLATFORM_ACTIVITY`, shown as "Platform"; VIEW, MANAGE): roles that held VIEW of any of the six keep VIEW, those that held MANAGE keep MANAGE, a role that held only CREATE gets VIEW. Running the data tools and changing the data model need MANAGE, as before. Audit Log and Retention are shown in the Platform module (they were in Security and Documents and Records). An application whose administrators maintained a retired function's setup keeps that for the set (upgrade script 42/05).

## Change - Help material (COMMON 153, #173)
- Every page of every application has a **Help** entry in the navigation bar. It opens the Help page (187) with the user guide, the training manual and the video link of the page the user is on, then those of the whole application.
- The material is **data**: it is added and changed on the **Help Material** screen (188, with its form 189; Platform - View / Manage), per application and page (page 0 = the whole application). A guide or manual is text; a video is a link (for example a GitHub Release asset, never a file in the database or git). New or updated training material therefore needs **no application release**.
- Every signed-in user may read the help; changing it needs Platform - Manage. An application adds the Help entry to its own navigation bar once (`REGISTER_MENU_ENTRY`, COMMON page 187); COMMON's own bar has it.
- First material: the user guide of every COMMON page (generated from `docs/components/*/user-guide.md` by `tools/help_seed.py`); a guide is added only for a page that has none, so what an administrator changed is kept.

## Change - An application registers its own help material (COMMON 154, #448)
- An application adds its help material when it is installed with `XXFND_HELP_PKG.REGISTER_MATERIAL` (application, page, kind, title, text or video link). It changes only its own application's rows and adds the material of a page and kind only when there is none yet, so what an administrator changed on the Help Material screen is kept.

## Change - Training videos are kept in the database (COMMON 155, #452)
- A **video** of the Help Material is an **uploaded file kept in the database** (ATP) and played in the Help page from there (an HTML5 player); a link is still possible beside it, or instead. The file is a video (MP4 or WebM) of at most 500 MB, uploaded on the Help Material form; a stored file can be replaced or removed there.
- Any signed-in user may play an enabled video; only Platform - Manage uploads, replaces or removes one.
- The videos are made by the pipeline from the browser test's pictures (a downloadable file of the release run, step 9.1b / 9.1c) and uploaded to the database by an administrator - the pipeline's test database is not the user's.
- The video links COMMON 153 seeded (the GitHub release) are switched off by the upgrade (the rows stay: an upgrade never loses data; delete them on the Help Material screen); a link an administrator changed is kept.
