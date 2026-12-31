# Security - user guide

**What it is for.** Who may sign in and what they may do: users and their roles, roles and the privileges they grant, roles one person may not hold together (segregation of duties), and which rows each user and role can see.

**Who uses it and how.** Pages 103 / 104 (users and one user), 183 (assign a role), 184 (data access values of a role assignment); 105 / 106 (roles, one role), 182 (privileges), 107 / 108 (segregation of duties, one rule); 180 / 181 (data objects, one rule), 186 (organizations).

**Benefit.** One set of users, roles and privileges for every application, and one place for who sees which rows; applications register their roles, features and data objects and never keep their own.

## Before you start

Privileges `USERS_ACCESS.<action>` for VIEW, CREATE, MANAGE (one set for the whole feature: whoever manages users also manages roles, segregation of duties and data objects). The earlier `ROLES_PRIVILEGES` and `DATA_SECURITY` privileges are retired (COMMON 145).
Roles at install: Common Administrator (COMMON_ADMIN) holds every privilege of an admin feature (19c); other roles get them from the COMMON console.

## Step by step

### Users and Access (page 103)

The users of every application, with their roles and data access rules, so you see who has what without opening each user. A user is a local user (user name and password) or an employee who signs in with the company account. Open a user to change it, assign roles and data access, or see the effective access.

### User (page 104)

A user of every application: a local user (user name and password kept by APEX) or an employee who signs in with the company account. The user is on top; the tabs show the roles and privileges and the data access the user has. Release 96: the user's applications; their roles (with the roles inside them); and per role the data access values (e.g. Department = Finance, Procurement, with a different value for one screen when needed). Data access is given only through roles. A role of an application that keeps its users itself is shown read-only (change it in that application). Release 109: **Lock Account** and **Unlock Account** close or open the user's APEX account without disabling the user (APEX also locks it after too many failed sign-ins).

### Roles (page 105)

See the feature purpose above.

### Role (page 106)

An application role. Authorization schemes in the application check these codes.

*This page is opened from another page (a dialog); it is not opened from the menu.*

### Segregation of Duties (page 107)

See the feature purpose above.

### Segregation of Duties Rule (page 108)

Same record: one person may not act in both roles on one case. Global: never hold both roles.

*This page is opened from another page (a dialog); it is not opened from the menu.*

### Data Security (page 180)

Release 96 - which records a user sees. Each application registers its secured tables (data objects) with the column that decides access (its dimension, e.g. Department) and the owner column. A role reaches a data object at a level: all records, the given values of each user's role assignment, or own records. Data access is given only through roles; the values belong to the user's role assignment (User screen). Privileges decide what the user may do.

### Data Object (page 181)

Release 96 - a secured table: the column that decides access (its dimension, e.g. Department) and the owner column, and the roles that reach its records - all records, the given values of each user's role assignment, or own records. Only the application that owns the data object changes it (COMMON administrators: every application).

*This page is opened from another page (a dialog); it is not opened from the menu.*

### Privileges (page 182)

Every privilege of every feature and the roles that hold it. VIEW opens a feature, CREATE adds records, MANAGE changes them. Grant privileges on the Role screen (Roles tab).

### Assign (page 183)

One picker for every assignment of the Security screens: roles to a user, users to a role, data access rules to a user or a role, and users or roles to a data access rule. Search, select several and press Assign. What is assigned here shows at once on the other two screens. Access adds up: a user sees the rows allowed by any rule assigned to them or to one of their roles.

*This page is opened from another page (a dialog); it is not opened from the menu.*

### Data Access Values (page 184)

Release 96 - the values of one role assignment of a user, per dimension (e.g. Department). The default applies to every data object of the dimension; a value set for one data object (e.g. KYC Cases) replaces the default there only. Remove an object's values and it follows the default again.

*This page is opened from another page (a dialog); it is not opened from the menu.*

### Organizations (page 186)

Release 96 - departments, organizations, business units and similar: the values of the data access dimensions (e.g. Department). A user's role assignment is given values from here (User screen). Local rows are kept here; Fusion HCM rows come from the HCM organizations API later.

## More

Video and subtitles: `video.md`, `subtitles.vtt`. For developers of another application: `app-guide.md`.
