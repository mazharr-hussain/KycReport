# Security - setup manual

## Installation requirements

COMMON (application 135) is installed in schema XXFUSION in the install order of `db/manifest.json` (prerequisites check 00a first; 00b stops an install in the wrong schema). The first administrator is created at install (`bootstrap_admin`).

## Roles and privileges

Privileges `USERS_ACCESS.<action>` for VIEW, CREATE, MANAGE (one set for the whole feature: whoever manages users also manages roles, segregation of duties and data objects). The earlier `ROLES_PRIVILEGES` and `DATA_SECURITY` privileges are retired (COMMON 145).
Roles at install: Common Administrator (COMMON_ADMIN) holds every privilege of an admin feature (19c); other roles get them from the COMMON console.

## Pages

- 103 Users and Access
- 104 User
- 105 Roles
- 106 Role
- 107 Segregation of Duties
- 108 Segregation of Duties Rule
- 180 Data Security
- 181 Data Object
- 182 Privileges
- 183 Assign
- 184 Data Access Values
- 186 Organizations

## Database objects

- tables: `XXFND_ASSIGNMENT_VALUES`, `XXFND_DATA_DIMENSIONS`, `XXFND_DATA_OBJECTS`, `XXFND_DATA_RULE_ASSIGNMENTS`, `XXFND_DATA_SECURITY_RULES`, `XXFND_FEATURES`, `XXFND_FEATURE_PAGES`, `XXFND_PRIVILEGES`, `XXFND_ROLES`, `XXFND_ROLE_DATA_ACCESS`, `XXFND_ROLE_MEMBERS`, `XXFND_ROLE_PRIVILEGES`, `XXFND_SOD_RULES`, `XXFND_USERS`, `XXFND_USER_APPLICATIONS`, `XXFND_USER_ROLES`, `XXHR_ORGANIZATIONS`
- views: `XXFND_EFFECTIVE_ACCESS_V`, `XXFND_USER_DATA_ACCESS_V`, `XXFND_USER_ROLES_V`, `XXFND_USER_ROLE_TREE_V`
- packages: `XXFND_PRIVILEGE_PKG`, `XXFND_USER_PKG`, `XXFND_VPD_PKG`
- triggers: `XXFND_DATA_RULES_ASSIGN`, `XXFND_ROLES_EVERY_ROLE`, `XXFND_SOD_RULES_ORDER`, `XXFND_USER_ROLES_USER`

## Connecting an application

See `app-guide.md` (what to register and how to link to the pages).
