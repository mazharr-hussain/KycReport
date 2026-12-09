# Security - requirements (COMMON)

Functional requirements of the component. Source of truth: this file (changed in the same PR as the code); the
application summary is `repos/common/docs/README.md`.

## Users and access

- **Purpose:** users, their roles and their data access.
- **What it does:** maintains users (local or SSO, mapped to employees) and the applications each may use; assigns roles and data access rules; runs every application's sign-in and authorization.
- **Why:** one user record and one role assignment for all applications.

* **How it works:** at sign-in COMMON loads the user's roles, applications and data access; each page's authorization asks COMMON. Employees sync daily from Fusion HCM.
* **How it's built:** *APEX:* authentication with post-authentication, authorization schemes, automation (Fusion HCM sync), REST data source, reports. *Custom:* `XXFND_USER_PKG`, 9 tables, 3 views.

- **DB objects:** *Own:* Tables: XXFND\_ASSIGNMENT\_VALUES, XXFND\_DATA\_DIMENSIONS, XXFND\_DATA\_OBJECTS, XXFND\_ROLE\_DATA\_ACCESS, XXFND\_ROLE\_MEMBERS, XXFND\_USERS, XXFND\_USER\_APPLICATIONS, XXFND\_USER\_ROLES, XXHR\_ORGANIZATIONS; Views: XXFND\_USER\_DATA\_ACCESS\_V, XXFND\_USER\_ROLES\_V, XXFND\_USER\_ROLE\_TREE\_V; Packages: XXFND\_USER\_PKG; Triggers: XXFND\_USER\_ROLES\_USER. *Uses:* XXFND\_APPLICATIONS, XXFND\_DATA\_SECURITY\_RULES, XXFND\_EFFECTIVE\_ACCESS\_V, XXFND\_FEATURES, XXFND\_LOOKUP\_VALUES\_VL, XXFND\_PRIVILEGES, XXFND\_PRIVILEGE\_PKG, XXFND\_ROLES, XXFND\_ROLE\_PRIVILEGES, XXFND\_VPD\_PKG, XXHR\_EMPLOYEES.

* **Shared components:** App items: G\_ADMIN\_APP; Authorizations: admin-area, page-create, page-manage, page-submit, page-view; Automations: fusion-hcm-sync; REST data sources: FUSION\_HCM\_WORKERS; Authentication schemes; Breadcrumb: breadcrumb; Lists: administration; Page groups: administration.

## Roles and privileges (from the former roles privileges component)

- **Purpose:** roles, the privileges they grant, and segregation of duties.
- **What it does:** roles within roles; privileges per feature (View / Create / Manage); SoD rules. Every page is mapped to a feature and opened with the privilege on it. Self-service pages (My Tasks, Notifications and similar) are open to any signed-in user, who sees only their own data.
- **Why:** page access is data-driven, and SoD is enforced once for all applications.

* **How it works:** each page belongs to a feature; a role grants View, Create or Manage on features; the page's authorization checks the privilege; SoD rules block conflicting roles.
* **How it's built:** *APEX:* authorization schemes (page-view / page-create / page-manage), forms, reports. *Custom:* `XXFND_PRIVILEGE_PKG`, 6 tables, 1 view.

- **DB objects:** *Own:* Tables: XXFND\_FEATURES, XXFND\_FEATURE\_PAGES, XXFND\_PRIVILEGES, XXFND\_ROLES, XXFND\_ROLE\_PRIVILEGES, XXFND\_SOD\_RULES; Views: XXFND\_EFFECTIVE\_ACCESS\_V; Packages: XXFND\_PRIVILEGE\_PKG; Triggers: XXFND\_ROLES\_EVERY\_ROLE, XXFND\_SOD\_RULES\_ORDER. *Uses:* XXFND\_APPLICATIONS, XXFND\_DATA\_DIMENSIONS, XXFND\_DATA\_OBJECTS, XXFND\_LOOKUP\_PKG, XXFND\_ROLE\_DATA\_ACCESS, XXFND\_ROLE\_MEMBERS, XXFND\_USER\_PKG, XXFND\_USER\_ROLES\_V, XXFND\_VPD\_PKG.

* **Shared components:** App items: G\_ADMIN\_APP, G\_ADMIN\_LOCK; Authorizations: page-create, page-manage, page-submit, page-view; Breadcrumb: breadcrumb; LOVs: lov-applications, lov-privileges, lov-roles, lov-sod-scope; Lists: administration; Page groups: administration.

## Data security (from the former data security component)

- **Purpose:** which rows each user and role can see.
- **What it does:** data access rules by table, column and allowed values (data objects, dimensions, organizations), assigned to roles and users, with per-user overrides.
- **Why:** row-level security (VPD) for every application from one set of rules.

* **How it works:** database policies add each user's allowed values to every query on a protected table.
* **How it's built:** *Oracle:* Virtual Private Database (`DBMS_RLS`). *APEX:* reports and forms. *Custom:* `XXFND_VPD_PKG`, 2 tables.

- **DB objects:** *Own:* Tables: XXFND\_DATA\_RULE\_ASSIGNMENTS, XXFND\_DATA\_SECURITY\_RULES; Packages: XXFND\_VPD\_PKG; Triggers: XXFND\_DATA\_RULES\_ASSIGN. *Uses:* XXFND\_APPLICATIONS, XXFND\_ASSIGNMENT\_VALUES, XXFND\_DATA\_DIMENSIONS, XXFND\_DATA\_OBJECTS, XXFND\_PRIVILEGE\_PKG, XXFND\_ROLES, XXFND\_ROLE\_DATA\_ACCESS, XXFND\_SETUP\_COLUMNS\_V, XXFND\_USER\_ROLES\_V, XXHR\_ORGANIZATIONS.

* **Shared components:** App items: G\_ADMIN\_APP; Authorizations: page-submit, page-view; Breadcrumb: breadcrumb; Lists: administration; Page groups: administration.

## Data visibility rule (from the former data security component)

- **Setup data** (lookups, flexfields, categories, approval rules, templates, roles, menu entries): each application sees its own rows plus COMMON's shared rows; IT sees all.
- **Transaction data** (tasks, notifications, documents, information requests, e-mails): each user sees what they are allowed to, from every application.

## Change - Cleanup done (COMMON 108 / KYC 101) [users access]

- Removed: authorization `admin-app`, LOV `lov-dff-columns`, table `XXFND_TRANSMISSIONS` (dropped on a database only while it is empty), and the 5 wrapper routines (the install calls `XXFND_SCHEMA_PKG` directly).
- Kept: `XXFND_INTEGRATION_CHANGES_V` is used (read through the configuration tables). `XXFND_DOCUMENT_VERSIONS_V` and `XXFND_QA_HISTORY_V` are kept as application-facing views.
- Page 116 (Notification Delivery) uses the shared LOVs `ENABLED_APPLICATIONS` and `NOTIFICATION_TEMPLATES`.
- COMMON no longer names KYC: the party-details access rule moved to the KYC party package, there is no `KYC` fallback for upload limits, KYC lookups are registered by KYC only, the KYC-dependent tests moved to KYC, and the comments use generic examples.
- Lists, LOVs and authorizations are one file per component.

## Change - Servers and users from APEX (COMMON 109) [users access]

- Servers map the workspace's APEX Remote Servers and Web Credentials (listed read-only on Servers); COMMON keeps only the mapping.
- OCI region and namespace are read from the Remote Server URL; the SharePoint / Outlook OAuth token URL comes from an Authentication Remote Server.
- Users: account status (Active / Locked / SSO), failed sign-ins, Lock and Unlock Account.

## Change - Menu group page, RFI lookups (COMMON 111) [users access]

- Clicking a menu group opens its group page (page 100): the group's entries the user may open, as cards. The breadcrumb's group level opens the same page. Works for every application's menu.
- `RFI_STATUS`, `RFI_RECIPIENT_TYPE` and `RFI_CATEGORY` are shared COMMON lookups.
- The `KYC_USER` scheme is retired; every application uses `APP_USER` (KYC must switch: COMMON-ISSUES C18).
- Fix: the release 109 install of `XXFND_SERVERS_V` failed in SQL Developer (a comment ending with `;`).
- Retention stays a placeholder.

## Change - Role grants switched by a routine (COMMON 123) [users access]

- An application switches a user's grant of one of its roles off and on with `XXFND_USER_PKG.SET_ROLE_ENABLED` (by user and role name; a role of another application is refused) - never by changing XXFND_USER_ROLES (I-013).

## Change - Account status for every administrator (COMMON 126) [users access]

- Users (page 103): the Account column (Locked / Active / SSO) reads the workspace's APEX accounts view, so it shows for every COMMON administrator - not only APEX workspace administrators, for whom it was empty and logged an error per row (I-095).
- `SET_ROLE_ENABLED` works for an application outside an APEX session (its job or install): its own role is checked; in an APEX session the user still needs the role-assignment privilege.

## Change - Feature structure (COMMON 145, #402)

- Users and Access, Roles and Privileges (with Segregation of Duties) and Data Security are one feature, Security: pages 103, 104, 183, 184 (users, their roles, data access values), 105 - 108 and 182 (roles, privileges, segregation of duties), 180, 181 and 186 (data objects, rules, organizations), the user, privilege and data-rule packages, tables, triggers, views and the Fusion HCM sync automation. No page number, name or alias changed.
- One privilege set (code `USERS_ACCESS`, shown as "Security"; VIEW, CREATE, MANAGE): roles that held the retired `ROLES_PRIVILEGES` or `DATA_SECURITY` privileges keep the same level and the grants are copied before the old sets are removed (the administrator is never without access). Because it is one set, whoever manages users now also manages roles, segregation of duties and data objects (no separate delegation), and the other way round. An application whose administrators maintained their setup keeps that for the set (upgrade script 42/07).
- The tabs follow one another on the role and data pages: Roles, Privileges, Segregation of Duties, Data Objects, Organizations.
- Two data-access models exist side by side (the release-79 data rules and the release-96 data objects); no behaviour changed here, a separate check follows.

