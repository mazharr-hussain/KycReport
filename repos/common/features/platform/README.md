# Platform

COMMON component, module Platform (feature code `PLATFORM_ACTIVITY`, shown as "Platform").

## Purpose
How the platform is used and what it holds: activity and performance of every application, the live data model, the data tools (delete an application's test data, create sample data), the purge of COMMON's transaction data of one application, the audit log and the retention policies.

## Usage
Page 188 / 189 (Help Material: the guides, manuals and video links of the Help entry; a list and a form, release 153) and the Help page 187 (opened from the navigation bar of every application, shows the material of the page the user is on). Page 170 (Platform Activity: page views, top users, errors, page performance), 175 / 176 / 177 (Data Model: objects, one object, the diagram), 178 (Data Tools: choose an application and one of its registered tools, dry run or real run), 111 (Audit Log), 112 (Retention Policies: a message only until retention is built). The purge (`XXFND_PURGE_PKG`) is called by the application's own purge package (KYC: `XXCMP_PURGE_PKG`) or by the Data Tools page; it has no screen.

## Benefit
One place for IT to see how the platform runs, to reset test environments safely, and to read the audit trail; an application never deletes COMMON rows with its own SQL.

## Depends on (objects of these components are named in its files)
applications, attachments, communications, reference-data, security, workflow

## Used by (COMMON components)
applications, attachments, integrations, reference-data, security, workflow

## Installation requirements
COMMON (application 135) is installed in schema XXFUSION in the install order of `db/manifest.json` (prerequisites check 00a first; 00b stops an install in the wrong schema). The data tools and the purge each need their setting enabled first (Lookups, Data Tools Settings: Allow data purge, Allow sample data; off until an administrator enables them).

## Application objects
### Pages
- 111 Audit Log (`pages/p00111-audit-log.apx`)
- 112 Retention Policies (`pages/p00112-retention-policies.apx`)
- 170 Platform Activity (`pages/p00170-platform-activity.apx`)
- 175 Data Model (`pages/p00175-data-model.apx`)
- 176 Database Object (`pages/p00176-database-object.apx`)
- 177 Data Model Diagram (`pages/p00177-data-model-diagram.apx`)
- 178 Data Tools (`pages/p00178-data-tools.apx`)

### Shared components
- `shared-components/lovs/lov-dm-applications.apx`, `shared-components/lovs/lov-jurisdiction.apx` (used by KYC's mandatory-document rule; moves to Reference Data with the lookups)

## Setup

Help material: add or change a guide, manual or video link on **Help Material** (Platform - Manage). For a new application, register its Help entry once in its navigation bar (`XXFND_APPLICATION_PKG.REGISTER_MENU_ENTRY`, menu TOP_BAR, a COMMON page, page 187); after that, only material is added, never code. The pipeline makes the videos and documents of every release from the pictures of the browser test and uploads the videos to the release `training-videos`.

## Database objects (schema XXFUSION)
- tables: `XXFND_AUDIT_LOG`, `XXFND_DATA_TOOLS`, `XXFND_DATA_TOOL_RUNS`, `XXFND_DM_APP_SCOPES`, `XXFND_DM_TABLE_GROUPS`, `XXFND_HELP_MATERIAL`, `XXFND_RETENTION_POLICIES`
- packages: `XXFND_AUDIT_PKG`, `XXFND_DATA_MODEL_PKG`, `XXFND_DATA_TOOL_PKG`, `XXFND_PURGE_PKG`, `XXFND_RETENTION_PKG`

## Roles and privileges
Privileges `PLATFORM_ACTIVITY.<action>` for VIEW and MANAGE (one set for the whole feature, administrators only; VIEW opens the pages, MANAGE changes the data model setup and runs the data tools). The earlier `DATA_MODEL`, `DATA_TOOLS`, `AUDIT_LOG` and `RETENTION` privileges are retired (COMMON 145).
Roles at install: Common Administrator (COMMON_ADMIN) holds every privilege of an admin feature (19c); other roles get them from the COMMON console.

## How another application uses it
Step by step for an application: `repos/common/docs/components/platform/app-guide.md`.

1. The application is onboarded (Applications, or its own install with the generic script 00c-onboard-with-common.sql). 2. Its schema gets the grants (SELECT, REFERENCES, EXECUTE - no INSERT, UPDATE or DELETE) and creates synonyms for the COMMON objects (script 00c does both). 3. It registers its rows through the COMMON REGISTER_* routines and changes COMMON data only through COMMON routines (golden rule; no direct SQL). 4. It links to COMMON pages with link type "page in a different application" (`app: COMMON`, same session). 5. Its users get the privileges through roles in the COMMON console.

The application registers its tools with `XXFND_DATA_TOOL_PKG.REGISTER_TOOL` (KYC: Purge and Sample Data), its table groups with `XXFND_DATA_MODEL_PKG.REGISTER_TABLE_GROUP`, and its purge calls `XXFND_PURGE_PKG.PURGE_APPLICATION`. Audit triggers are created with `XXFND_AUDIT_PKG.CREATE_AUDIT_TRIGGER`.

### Public routines
- `XXFND_AUDIT_PKG`: CLEAR_CHANGE_REASON, CREATE_AUDIT_TRIGGER, CREATE_CONFIG_AUDIT_TRIGGERS, GET_CHANGE_REASON, LOG_CHANGE, SET_CHANGE_REASON
- `XXFND_DATA_MODEL_PKG`: APP_VISIBLE, ERD_SOURCE, FULL_DICTIONARY, INDEX_COLUMNS, REGISTER_TABLE_GROUP, SET_OBJECT_PREFIX, UNREGISTER_APPLICATION, UNREGISTER_TABLE_GROUP (registration: REGISTER_TABLE_GROUP)
- `XXFND_DATA_TOOL_PKG`: AUTHORISED_RUN_YN, SETTING_ENABLED_YN, REGISTER_TOOL, QUEUE_RUN, EXECUTE_RUN, CHECK_ALLOWED
- `XXFND_PURGE_PKG`: PURGE_APPLICATION
- `XXFND_RETENTION_PKG`: IS_ACTIVE, POLICY_FOR, RUN (a placeholder that changes nothing)

## Tests
- in `../../tests/` (whole application)

## Files
See `repos/common/docs/components/platform/technical.md` (generated on every build): pages, database objects, shared components, configuration and tests.
