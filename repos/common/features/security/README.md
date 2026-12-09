# Security

COMMON component, module Security (feature code `USERS_ACCESS`, shown as "Security").

## Purpose
Who may sign in and what they may do: users and their roles, roles and the privileges they grant, roles one person may not hold together (segregation of duties), and which rows each user and role can see.

## Usage
Pages 103 / 104 (users and one user), 183 (assign a role), 184 (data access values of a role assignment); 105 / 106 (roles, one role), 182 (privileges), 107 / 108 (segregation of duties, one rule); 180 / 181 (data objects, one rule), 186 (organizations).

## Benefit
One set of users, roles and privileges for every application, and one place for who sees which rows; applications register their roles, features and data objects and never keep their own.

## Depends on (objects of these components are named in its files)
applications, attachments, communications, integrations, platform, reference-data, workflow

## Used by (COMMON components)
applications, attachments, communications, integrations, platform, reference-data, workflow

## Installation requirements
COMMON (application 135) is installed in schema XXFUSION in the install order of `db/manifest.json` (prerequisites check 00a first; 00b stops an install in the wrong schema). The first administrator is created at install (`bootstrap_admin`).

## Application objects
### Pages
- 103 Users (`pages/p00103-users.apx`)
- 104 User (`pages/p00104-user.apx`)
- 105 Roles (`pages/p00105-roles.apx`)
- 106 Role (`pages/p00106-role.apx`)
- 107 Segregation of Duties (`pages/p00107-segregation-of-duties.apx`)
- 108 Segregation of Duties Rule (`pages/p00108-segregation-of-duties-rule.apx`)
- 180 Data Security (`pages/p00180-data-security.apx`)
- 181 Data Security Rule (`pages/p00181-data-security-rule.apx`)
- 182 Privileges (`pages/p00182-privileges.apx`)
- 183 Assign (`pages/p00183-assign.apx`)
- 184 Data Access Values (`pages/p00184-data-access-values.apx`)
- 186 Organizations (`pages/p00186-organizations.apx`)

### Shared components
- `shared-components/lovs/lov-privileges.apx`, `shared-components/lovs/lov-sod-scope.apx`, `shared-components/automations/fusion-hcm-sync.apx`

## Database objects (schema XXFUSION)
- tables: `XXFND_ASSIGNMENT_VALUES`, `XXFND_DATA_DIMENSIONS`, `XXFND_DATA_OBJECTS`, `XXFND_DATA_RULE_ASSIGNMENTS`, `XXFND_DATA_SECURITY_RULES`, `XXFND_FEATURES`, `XXFND_FEATURE_PAGES`, `XXFND_PRIVILEGES`, `XXFND_ROLES`, `XXFND_ROLE_DATA_ACCESS`, `XXFND_ROLE_MEMBERS`, `XXFND_ROLE_PRIVILEGES`, `XXFND_SOD_RULES`, `XXFND_USERS`, `XXFND_USER_APPLICATIONS`, `XXFND_USER_ROLES`, `XXHR_ORGANIZATIONS`
- views: `XXFND_EFFECTIVE_ACCESS_V`, `XXFND_USER_DATA_ACCESS_V`, `XXFND_USER_ROLES_V`, `XXFND_USER_ROLE_TREE_V`
- packages: `XXFND_PRIVILEGE_PKG`, `XXFND_USER_PKG`, `XXFND_VPD_PKG`
- triggers: `XXFND_DATA_RULES_ASSIGN`, `XXFND_ROLES_EVERY_ROLE`, `XXFND_SOD_RULES_ORDER`, `XXFND_USER_ROLES_USER`

## Roles and privileges
Privileges `USERS_ACCESS.<action>` for VIEW, CREATE, MANAGE (one set for the whole feature: whoever manages users also manages roles, segregation of duties and data objects). The earlier `ROLES_PRIVILEGES` and `DATA_SECURITY` privileges are retired (COMMON 145).
Roles at install: Common Administrator (COMMON_ADMIN) holds every privilege of an admin feature (19c); other roles get them from the COMMON console.

## How another application uses it
Step by step for an application: `repos/common/docs/components/security/app-guide.md`.

1. The application is onboarded (Applications, or its own install with the generic script 00c-onboard-with-common.sql). 2. Its schema gets the grants (SELECT, REFERENCES, EXECUTE - no INSERT, UPDATE or DELETE) and creates synonyms for the COMMON objects (script 00c does both). 3. It registers its rows through the COMMON REGISTER_* routines and changes COMMON data only through COMMON routines (golden rule; no direct SQL). 4. It links to COMMON pages with link type "page in a different application" (`app: COMMON`, same session). 5. Its users get the privileges through roles in the COMMON console.

An application registers its roles, features, privileges, SoD rules, data objects, dimensions and rules (`XXFND_PRIVILEGE_PKG.REGISTER_*`, `XXFND_VPD_PKG.REGISTER_*`) and assigns roles with `XXFND_USER_PKG.ASSIGN_ROLE`.

### Public routines
- `XXFND_USER_PKG`: ASSIGN_ROLE, AUTHORIZED, BOOTSTRAP_ADMIN, CREATE_LOCAL_USER, EMPLOYEE_USER, END_APPLICATION, ENSURE_APEX_ACCOUNT, GRANT_APPLICATION, HOME_APPLICATION, IN_GROUP, IS_LOCAL, LOAD_USER_ROLES, MAP_LOGIN_USER, POST_AUTH_LOCAL, POST_AUTH_SSO, RENAME_USER, RENAMING, RESET_PASSWORD, SAVE_USER, SET_ENABLED, UNASSIGN_ROLE
- `XXFND_PRIVILEGE_PKG`: ADD_ROLE_MEMBER, ADD_ROLE_PRIVILEGE, CAN_CHANGE, CAN_VIEW_SENSITIVE, CURRENT_APPLICATION_ID, GIVE_EVERY_ROLE_PRIVILEGES, HAS_ANY_ADMIN_PRIVILEGE, HAS_ANY_PRIVILEGE, HAS_ANY_ROLE, HAS_ANY_ROLE_YN, HAS_PAGE_PRIVILEGE, HAS_PAGE_REQUEST_PRIVILEGE, HAS_PRIVILEGE, HAS_PRIVILEGE_YN, HAS_ROLE, HAS_ROLE_YN, REGISTER_FEATURE, REGISTER_FEATURE_PAGE, REGISTER_PRIVILEGE, REGISTER_ROLE, REGISTER_SOD_RULE, REMOVE_ROLE_MEMBER, ROLE_PRIVILEGE_LIST, SET_ROLE_PRIVILEGES, SOD_CONFLICT, SYNC_CURRENT_APPLICATION, UNREGISTER_APPLICATION, UNREGISTER_FEATURE, UNREGISTER_FEATURE_PAGE, UNREGISTER_PRIVILEGE, UNREGISTER_ROLE (registration: REGISTER_FEATURE, REGISTER_FEATURE_PAGE, REGISTER_PRIVILEGE, REGISTER_ROLE, REGISTER_SOD_RULE)
- `XXFND_VPD_PKG`: ALLOWED_VALUES, APPLY_POLICIES, ASSIGNMENT_VALUES, ASSIGN_RULE, BEGIN_TRUSTED, CLEAR_CACHE, END_TRUSTED, GRANT_DATA_ACCESS, IS_TRUSTED, POLICY, REGISTER_DATA_OBJECT, REGISTER_DATA_RULE, REGISTER_DIMENSION, REVOKE_DATA_ACCESS, SAVE_ORGANIZATION, SET_ASSIGNMENT_VALUES, UNASSIGN_RULE, UNREGISTER_APPLICATION (registration: REGISTER_DATA_OBJECT, REGISTER_DATA_RULE, REGISTER_DIMENSION)

## Tests
- in `../../tests/` (whole application)

## Files
See `repos/common/docs/components/security/technical.md` (generated on every build): pages, database objects, shared components, configuration and tests.
