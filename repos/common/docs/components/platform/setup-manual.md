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

## Database objects

- tables: `XXFND_AUDIT_LOG`, `XXFND_DATA_TOOLS`, `XXFND_DATA_TOOL_RUNS`, `XXFND_DM_APP_SCOPES`, `XXFND_DM_TABLE_GROUPS`, `XXFND_RETENTION_POLICIES`
- packages: `XXFND_AUDIT_PKG`, `XXFND_DATA_MODEL_PKG`, `XXFND_DATA_TOOL_PKG`, `XXFND_PURGE_PKG`, `XXFND_RETENTION_PKG`

## Connecting an application

See `app-guide.md` (what to register and how to link to the pages).
