# Applications - setup manual

## Installation requirements

COMMON (application 135) is installed in schema XXFUSION in the install order of `db/manifest.json` (prerequisites check 00a first; 00b stops an install in the wrong schema). Script `db/admin/onboard-application.sql` (as XXFUSION) registers a new application; its schema then gets the grants.

## Roles and privileges

Privileges `APPLICATIONS.<action>` for VIEW, CREATE, MANAGE (one set for the whole feature: pages 160, 162 - 169 and 10020 - 10023). The earlier `APP_SETTINGS`, `OPTIONAL_FEATURES` and `APPLICATION_MENU` privileges are retired (COMMON 145).
Roles at install: Common Administrator (COMMON_ADMIN) holds every privilege of an admin feature (19c); other roles get them from the COMMON console.

## Pages

- 100 Modules
- 160 Applications
- 162 Setup Types
- 163 Setup Type
- 164 Subscriptions
- 165 Application Journey
- 166 Application
- 167 Application Menu
- 168 Menu Entry
- 169 Application Menu
- 10020 Optional Features
- 10021 Optional Feature
- 10022 Application Settings
- 10023 Application Setting

## Database objects

- tables: `XXFND_APPLICATIONS`, `XXFND_APPLICATION_FUNCTIONS`, `XXFND_SETUP_TYPES`
- views: `XXFND_ADMIN_APPLICATIONS_V`, `XXFND_ADMIN_MENU_V`, `XXFND_MODULES_V`, `XXFND_SETUP_COLUMNS_V`, `XXFND_SETUP_ROWS_V`, `XXFND_SETUP_TABLES_V`
- packages: `XXFND_APPLICATION_PKG`, `XXFND_APP_SETTING_PKG`, `XXFND_SETUP_TYPE_PKG`
- sequences: `XXFND_APPLICATIONS_S`
- triggers: `XXFND_APPLICATIONS_ID`
- seed: `XXFND_APPLICATIONS`

## Connecting an application

See `app-guide.md` (what to register and how to link to the pages).
