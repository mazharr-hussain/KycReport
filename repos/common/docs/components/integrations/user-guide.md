# Integrations - user guide

**What it is for.** Endpoints, purposes and the transmission log.

**Who uses it and how.** Pages 120 / 121 (servers), 122 / 123 (integration purposes), 124 / 125 (transmission log, a call).

**Benefit.** Every outbound call is logged and can be retried; servers and credentials are set up once.

## Before you start

Privileges `INTEGRATIONS.<action>` for VIEW, CREATE, MANAGE (VIEW opens its pages, CREATE adds, MANAGE changes and deletes); a page opens with the privilege on the feature it is mapped to.
Roles at install: Common Administrator (COMMON_ADMIN) holds every privilege of an admin feature (19c); other roles get them from the COMMON console.

## Step by step

### Servers (page 120)

The servers of the workspace, defined once by the COMMON administrator (release 86): each one is an APEX Remote Server (static ID) with its Web Credential, a type (storage: OCI Object Storage, SharePoint, UCM; integration: Fusion, REST, Outlook) and the type's details, with its state and health. Applications store documents on the storage servers (Document Storage) and integration purposes call the integration servers.

### Server (page 121)

One server of the workspace (release 86): linked to an APEX Remote Server (release 112: its name and URL are read from it) with its Web Credential and REST Source Catalogs, its type and the type's details - OCI Object Storage: region and namespace; SharePoint and Outlook (Microsoft Graph): the OAuth token URL. Test Connection sends one request to the server's URL and keeps the result. The URL and the secret are kept by the workspace administrator in Workspace Utilities, Remote Servers and Web Credentials (admin guide, "How to change a server").

*This page is opened from another page (a dialog); it is not opened from the menu.*

### Integration Purposes (page 122)

Which server (release 86) and REST Data Source serve each business purpose and whether it runs manually or automatically. Changes take effect after a second person approves them.

### Integration Purpose (page 123)

Maker-checker controlled: saving an approved purpose sends it back for approval. The one purpose form: opened from the Purposes tab, and from the application journey with the application preset (P123_APPLICATION_CODE). Release 112: the Catalog Service is chosen from the REST Source Catalogs of the purpose's server.

*This page is opened from another page (a dialog); it is not opened from the menu.*

### Transmission Log (page 124)

Every request to an outside system, from APEX's own web service log: time, URL, method, HTTP status and elapsed time. Calls made through the COMMON call procedure also show their purpose and record; a failed one can be retried from its detail. Calls a page makes directly through a REST Data Source are shown but not retried: repeat the action on that page.

### Call (page 125)

One call made through the COMMON call procedure: its purpose, server, record and result. A failed call can be retried (Integrations - Manage); the retry is a new call in the log. File transfers of the attachments are logged, not retried.

*This page is opened from another page (a dialog); it is not opened from the menu.*

## More

Video and subtitles: `video.md`, `subtitles.vtt`. For developers of another application: `app-guide.md`.
