# Feedback - setup manual

## Installation requirements

COMMON (application 135) is installed in schema XXFUSION in the install order of `db/manifest.json` (prerequisites check 00a first; 00b stops an install in the wrong schema). APEX feedback of the workspace.

## Roles and privileges

Privileges `USAGE_FEEDBACK.<action>` for VIEW, MANAGE (one set for the whole feature; VIEW opens pages 171 / 172, MANAGE records the follow-up). Page 173 is open to every signed-in user. The earlier `GIVE_FEEDBACK` privileges are retired (COMMON 145).
Roles at install: Common Administrator (27).

## Pages

- 171 Feedback
- 172 Feedback Follow-up
- 173 Give Feedback

## Database objects

- none of its own (it uses the objects of the components above)

## Connecting an application

See `app-guide.md` (what to register and how to link to the pages).
