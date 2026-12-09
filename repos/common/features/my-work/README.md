# My Work

COMMON component, module Workflow (feature code `MY_TASKS`, shown as "My Work").

## Purpose
The tasks and notifications of the signed-in user from every application, and the landing page of COMMON for the roles that may see it.

## Usage
Page 40 (the task list), 43 (the user's notifications), 143 (answer / review an information request), 144 (configuration change). Page 1 (COMMON Home): opened after sign-in to COMMON by a user who may see it; a start point to the setup screens that user may open.

## Benefit
One inbox for all applications, and one entry point for IT and delegated administrators.

## Depends on (objects of these components are named in its files)
attachments, communications, workflow

## Used by (COMMON components)
-

## Installation requirements
COMMON (application 135) is installed in schema XXFUSION in the install order of `db/manifest.json` (prerequisites check 00a first; 00b stops an install in the wrong schema).

## Application objects
### Pages
- 1 Home (`pages/p00001-home.apx`)
- 40 My Tasks (`pages/p00040-my-tasks.apx`)
- 43 Notifications (`pages/p00043-notifications.apx`)
- 143 Information Request (`pages/p00143-information-request.apx`)
- 144 Configuration Change (`pages/p00144-configuration-change.apx`)

### Shared components
-

## Database objects (schema XXFUSION)
- none of its own (it uses the objects of the components above)

## Roles and privileges
Privileges `MY_TASKS.<action>` (one set for the whole feature): VIEW and MANAGE, held by every role (each user then acts only on what the data and the task allow); CREATE = see the COMMON Home (page 1 and the post-login redirect), held by the Common Administrator and any role the COMMON console gives it. The earlier `COMMON_HOME` privilege is retired (COMMON 145).

## How another application uses it
Step by step for an application: `repos/common/docs/components/my-work/app-guide.md`.

1. The application is onboarded (Applications, or its own install with the generic script 00c-onboard-with-common.sql). 2. Its schema gets the grants (SELECT, REFERENCES, EXECUTE - no INSERT, UPDATE or DELETE) and creates synonyms for the COMMON objects (script 00c does both). 3. It registers its rows through the COMMON REGISTER_* routines and changes COMMON data only through COMMON routines (golden rule; no direct SQL). 4. It links to COMMON pages with link type "page in a different application" (`app: COMMON`, same session). 5. Its users get the privileges through roles in the COMMON console.

Link to COMMON page 40 (`app: COMMON`, or the entry My Tasks of `XXFND_APP_MENU_V`); the tasks of the application's workflows appear by themselves. Every signed-in user opens it (release 87) and sees only their own tasks. Page 1 is not used by other applications.

### Public routines
-

## Tests
- in `../../tests/` (whole application)

## Files
See `repos/common/docs/components/my-work/technical.md` (generated on every build): pages, database objects, shared components, configuration and tests.
