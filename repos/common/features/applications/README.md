# Applications

COMMON component, module Platform (feature `APPLICATIONS`).

## Purpose
Registered applications, the common functions switched on for each, their setup, the application settings and optional features of each, and the navigation (menu) of every application.

## Usage
IT registers (onboards) every application here (pages 160, 166), defines setup types and levels (162, 163), sees which applications subscribe to COMMON masters (164) and follows the application journey (165). Pages 10022 / 10023 list and change the APEX application settings of the running application; 10020 / 10021 include or exclude an application's build options named "Feature - ..."; 167 / 168 the menu of one application and 169 every page of every application (privilege, In Menus Of, Linked From, Opened From). Release 106: access to COMMON screens comes from the privileges of the application's roles (no "managed in the application").

## Benefit
One register of every application: COMMON knows each application, its APEX ID and schema, and grants and scopes everything (security, setup, workflow) by it.

## Depends on (objects of these components are named in its files)
attachments, communications, integrations, platform, reference-data, security, workflow

## Used by (COMMON components)
attachments, communications, feedback, integrations, platform, reference-data, security, workflow

## Installation requirements
COMMON (application 135) is installed in schema XXFUSION in the install order of `db/manifest.json` (prerequisites check 00a first; 00b stops an install in the wrong schema). Script `db/admin/onboard-application.sql` (as XXFUSION) registers a new application; its schema then gets the grants.

## Application objects
### Pages
- 160 Applications (`pages/p00160-applications.apx`)
- 162 Setup Types (`pages/p00162-setup-types.apx`)
- 163 Setup Type (`pages/p00163-setup-type.apx`)
- 164 Subscriptions (`pages/p00164-subscriptions.apx`)
- 165 Application Journey (`pages/p00165-application-journey.apx`)
- 166 Application (`pages/p00166-application.apx`)
- 167 Application Menu (`pages/p00167-application-menu.apx`), 168 Menu Entry (`pages/p00168-menu-entry.apx`), 169 All Pages (`pages/p00169-all-pages.apx`)
- 10020 Optional Features (`pages/p10020-optional-features.apx`), 10021 Optional Feature (`pages/p10021-optional-feature.apx`)
- 10022 Application Settings (`pages/p10022-application-settings.apx`), 10023 Application Setting (`pages/p10023-application-setting.apx`)

### Shared components
- `shared-components/lists.apx`

## Database objects (schema XXFUSION)
- tables: `XXFND_APPLICATIONS`, `XXFND_APPLICATION_FUNCTIONS`, `XXFND_SETUP_TYPES`
- views: `XXFND_ADMIN_APPLICATIONS_V`, `XXFND_ADMIN_MENU_V`, `XXFND_MODULES_V`, `XXFND_SETUP_COLUMNS_V`, `XXFND_SETUP_ROWS_V`, `XXFND_SETUP_TABLES_V`
- packages: `XXFND_APPLICATION_PKG`, `XXFND_APP_SETTING_PKG`, `XXFND_SETUP_TYPE_PKG`
- sequences: `XXFND_APPLICATIONS_S`
- triggers: `XXFND_APPLICATIONS_ID`
- seed: `XXFND_APPLICATIONS`

## Roles and privileges
Privileges today: `APPLICATIONS.<action>` (pages 160, 162 - 166), `APP_SETTINGS.<action>` (10022, 10023), `OPTIONAL_FEATURES.<action>` (10020, 10021) and `APPLICATION_MENU.<action>` (167 - 169), each VIEW, CREATE, MANAGE (APP_SETTINGS and OPTIONAL_FEATURES: VIEW, MANAGE). They are NOT merged into one set yet: KYC's System Administrator holds `APP_SETTINGS` for the settings of its own application, and one set would give it the Applications pages (register applications, setup types, subscriptions) too. Decision pending (COMMON 145, #394).
Roles at install: Common Administrator (COMMON_ADMIN) holds every privilege of an admin feature (19c); other roles get them from the COMMON console.

## How another application uses it
1. The application is onboarded (Applications, or its own install with the generic script 00c-onboard-with-common.sql). 2. Its schema gets the grants (SELECT, REFERENCES, EXECUTE - no INSERT, UPDATE or DELETE) and creates synonyms for the COMMON objects (script 00c does both). 3. It registers its rows through the COMMON REGISTER_* routines and changes COMMON data only through COMMON routines (golden rule; no direct SQL). 4. It links to COMMON pages with link type "page in a different application" (`app: COMMON`, same session). 5. Its users get the privileges through roles in the COMMON console.

Before anything else an application is onboarded: `XXFND_APPLICATION_PKG.ONBOARD` (or `apex/db/admin/onboard-application.sql`) with its APEX application ID and code. That grants the application schema the COMMON objects (`XXFND_SHARE_PKG.GRANT_TO`); the application then creates synonyms for them (KYC: script 03). Its own pages call PAGE_ALLOWED / IS_DELEGATED to respect what IT lets it manage. Release 87: the application's own install can register it with the generic script `00c-onboard-with-common.sql` (XXFND_ONBOARD_PKG.ONBOARD_SELF; IT switch: COMMON setting ONBOARD_SELF_ALLOWED), and its navigation list for the common functions is `select * from xxfnd_app_menu_v where app_alias = :APP_ALIAS` (entries maintained here; the application adds its own with REGISTER_MENU_ENTRY). Release 88: every REGISTER_* routine has an UNREGISTER_* routine, and deleting a disabled application removes the setup it registered.

### Public routines
- `XXFND_APPLICATION_PKG`: ADMINISTERS_ANY, APEX_APP_ID, APP_ALLOWED, ASSERT_SAME_APPLICATION, CAN_ADMINISTER, CHECK_LEVEL, COMMON_FUNCTIONS, CREATE_TRIGGERS, DEFAULT_APPLICATION, DELETE_APPLICATION, DELETE_BLOCKER, DELETE_MENU_ENTRY, ENSURE_MENU, ENSURE_ROWS, ENTRY_VISIBLE, FEATURE_APPS, FEEDBACK_FOLLOW_UP, IS_COMMON_ADMIN, IS_DELEGATED, LOCAL_PAGE, MAINTAIN_MENU_ENTRY, MENU_URL, MENU_VISIBLE, ONBOARD, PAGE_TYPE, POLICY_CHANGE, POLICY_READ, REGISTERED_CODE, REGISTER_APPLICATION, REGISTER_MENU_ENTRY, REMOVE_ALL_REGISTERED, REMOVE_REGISTERED, SAVE_APPLICATION, SAVE_MENU_ENTRY, SAVE_SETUP_TYPE_APPS, SCOPED_TABLES, SETUP_CODE, SETUP_PAGE_URL, SET_APEX_ID, SET_ENABLED, SUBMIT_FEEDBACK, SYNC_MENU, UNREGISTER_MENU_ENTRY (registration: REGISTER_APPLICATION, REGISTER_MENU_ENTRY)

## Tests
- in `../../tests/` (whole application)

## Files
See `repos/common/docs/components/applications/technical.md` (generated on every build): pages, database objects, shared components, configuration and tests.
