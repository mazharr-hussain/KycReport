# Integrations - setup manual

## Installation requirements

COMMON (application 135) is installed in schema XXFUSION in the install order of `db/manifest.json` (prerequisites check 00a first; 00b stops an install in the wrong schema). APEX web credentials and remote servers of the workspace; Fusion HCM sync needs FUSION_BASE_URL and its credential.

## Roles and privileges

Privileges `INTEGRATIONS.<action>` for VIEW, CREATE, MANAGE (VIEW opens its pages, CREATE adds, MANAGE changes and deletes); a page opens with the privilege on the feature it is mapped to.
Roles at install: Common Administrator (COMMON_ADMIN) holds every privilege of an admin feature (19c); other roles get them from the COMMON console.

## Pages

- 120 Servers
- 121 Server
- 122 Integration Purposes
- 123 Integration Purpose
- 124 Transmission Log
- 125 Call

## Database objects

- tables: `XXFND_INTEGRATION_CALLS`, `XXFND_INTEGRATION_ENDPOINTS`, `XXFND_INTEGRATION_PURPOSES`, `XXFND_INT_ENDPOINTS`, `XXFND_SERVERS`, `XXFND_TRANSMISSIONS`
- views: `XXFND_INTEGRATION_CHANGES_V`, `XXFND_SERVERS_V`
- packages: `XXFND_INTEGRATION_PKG`
- triggers: `XXFND_INT_PURPOSES_MC`

## Connecting an application

See `app-guide.md` (what to register and how to link to the pages).
