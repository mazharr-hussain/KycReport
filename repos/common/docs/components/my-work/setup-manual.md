# My Work - setup manual

## Installation requirements

COMMON (application 135) is installed in schema XXFUSION in the install order of `db/manifest.json` (prerequisites check 00a first; 00b stops an install in the wrong schema).

## Roles and privileges

Privileges `MY_TASKS.<action>` (one set for the whole feature): VIEW and MANAGE, held by every role (each user then acts only on what the data and the task allow); CREATE = see the COMMON Home (page 1 and the post-login redirect), held by the Common Administrator and any role the COMMON console gives it. The earlier `COMMON_HOME` privilege is retired (COMMON 145).

## Pages

- 1 Home
- 40 My Tasks
- 43 Notifications
- 143 Information Request
- 144 Configuration Change

## Database objects

- none of its own (it uses the objects of the components above)

## Connecting an application

See `app-guide.md` (what to register and how to link to the pages).
