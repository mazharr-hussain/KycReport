# Platform - setup manual

## Installation requirements

COMMON (application 135) is installed in schema XXFUSION in the install order of `db/manifest.json` (prerequisites check 00a first; 00b stops an install in the wrong schema). The data tools and the purge each need their setting enabled first (Lookups, Data Tools Settings: Allow data purge, Allow sample data; off until an administrator enables them).

## Roles and privileges

Privileges `PLATFORM_ACTIVITY.<action>` for VIEW and MANAGE (one set for the whole feature, administrators only; VIEW opens the pages, MANAGE changes the data model setup and runs the data tools). The earlier `DATA_MODEL`, `DATA_TOOLS`, `AUDIT_LOG` and `RETENTION` privileges are retired (COMMON 145).
Roles at install: Common Administrator (COMMON_ADMIN) holds every privilege of an admin feature (19c); other roles get them from the COMMON console.

## Pages

- 111 Audit Log
- 112 Retention
- 170 Platform Activity
- 175 Data Model
- 176 Database Object
- 177 Data Model Diagram
- 178 Data Tools
- 187 Help
- 188 Help Material
- 189 Help Material

## Database objects

- tables: `XXFND_AUDIT_LOG`, `XXFND_DATA_TOOLS`, `XXFND_DATA_TOOL_RUNS`, `XXFND_DM_APP_SCOPES`, `XXFND_DM_TABLE_GROUPS`, `XXFND_HELP_MATERIAL`, `XXFND_RETENTION_POLICIES`
- packages: `XXFND_AUDIT_PKG`, `XXFND_DATA_MODEL_PKG`, `XXFND_DATA_TOOL_PKG`, `XXFND_PURGE_PKG`, `XXFND_RETENTION_PKG`

## Setup

Help material: add or change a guide, manual or video link on **Help Material** (Platform - Manage). For a new application, register its Help entry once in its navigation bar (`XXFND_APPLICATION_PKG.REGISTER_MENU_ENTRY`, menu TOP_BAR, a COMMON page, page 187); after that, only material is added, never code. The pipeline makes the videos and documents of every release from the pictures of the browser test and uploads the videos to the release `training-videos`.

## Connecting an application

See `app-guide.md` (what to register and how to link to the pages).
