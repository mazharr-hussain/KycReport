# COMMON (app 135) - requirements summary

COMMON is the one shared platform every application uses as it is (schema XXFUSION, APEX app 135). This page is the
summary of the complete requirements; each component's detail is in `components/<component>/requirements.md`, next to its
technical document and (to be written) its user guide, training manual, setup manual, video, narration and subtitles.

This file is synced to the README of the GitHub Project "Common Application" on every merge to main.

## Components

| Component | Purpose | Documents |
|---|---|---|
| Applications | registered applications, their setup types, subscriptions and journey, application settings, optional features and the menu of every application. | [requirements](components/applications/requirements.md) · [technical](components/applications/technical.md) · [guide for applications](components/applications/app-guide.md) |
| Attachments | document categories, storage, where attachments appear, and the documents of a record (add, replace, view). | [requirements](components/attachments/requirements.md) · [technical](components/attachments/technical.md) · [guide for applications](components/attachments/app-guide.md) |
| Communications | e-mails with outside people about a record, and the notification templates, delivery rules and log. | [requirements](components/communications/requirements.md) · [technical](components/communications/technical.md) · [guide for applications](components/communications/app-guide.md) |
| Feedback | give feedback on any page of any application, and read and follow it up. | [requirements](components/feedback/requirements.md) · [technical](components/feedback/technical.md) · [guide for applications](components/feedback/app-guide.md) |
| Integrations | outbound connections and their log. | [requirements](components/integrations/requirements.md) · [technical](components/integrations/technical.md) · [guide for applications](components/integrations/app-guide.md) |
| My Work | the COMMON home page and one inbox for the signed-in user: tasks and notifications from every application. | [requirements](components/my-work/requirements.md) · [technical](components/my-work/technical.md) · [guide for applications](components/my-work/app-guide.md) |
| Platform | how every application is used and performs, its data model, the data tools (test and sample data, purge), the audit log and the retention policies. | [requirements](components/platform/requirements.md) · [technical](components/platform/technical.md) · [guide for applications](components/platform/app-guide.md) |
| Reference Data | lookups (lists of values), and the value sets and descriptive flexfields that use them. | [requirements](components/reference-data/requirements.md) · [technical](components/reference-data/technical.md) · [guide for applications](components/reference-data/app-guide.md) |
| Security | users, their roles and data access, roles and the privileges they grant, segregation of duties, and which rows each user and role can see. | [requirements](components/security/requirements.md) · [technical](components/security/technical.md) · [guide for applications](components/security/app-guide.md) |
| Workflow | delegations, deadlines and the process catalogue, approval rules, the workflow monitor, configuration-change approvals, and information requests. | [requirements](components/workflow/requirements.md) · [technical](components/workflow/technical.md) · [guide for applications](components/workflow/app-guide.md) |

## Application-wide components - In use

- **Automations:** `fusion-hcm-sync` (daily employee sync from Fusion HCM), `fusion-objects-run` (runs due Fusion objects and the metadata check), `task-deadlines` (task deadlines and escalation). They run on their schedules.
- **App items:**
  - `NOTIFY_COUNT`: the notification badge in the menu.
  - `G_ADMIN_APP` and `G_ADMIN_LOCK`: the application an administrator is working on, used by the setup pages.
  - `G_RETURN_APP` and `G_USER_HOME_URL`: the way back to the user's home application.
- **App processes:** `JOURNEY_ACTIONS` (called from the global page), `USER_HOME` (called from Home), `SET_ADMIN_APP` (sets the working application).
- **App computations:** `notify-count` and `app-title`, run on every page.
- **Navigation:** lists `navigation-menu` and `navigation-bar` (every application's menu), the breadcrumb and the administration list.
- **Security:** authentication schemes (sign-in); authorizations `page-view`, `page-create`, `page-manage`, `page-submit`, `signed-in-user`, `admin-area`.
- **Workflow:** task definitions `CONFIG_CHANGE`, `RFI_RESPONSE`, `RFI_REVIEW`; workflows `CONFIG_CHANGE`, `RFI`.
- **Other:** email template `XXFND_STANDARD`, REST data sources `FUSION_HCM_WORKERS` and `FUSION_ROOT`, static files (icons, Mermaid), all shared LOVs except `lov-dff-columns`, and all 86 pages.

## Application-wide components - Planned (kept for future use)

- **REST data sources:** `OUTLOOK_MESSAGES`, `SHAREPOINT_DRIVES`, `UCM_CONTENT` (integration roadmap).
- **App items** `G_GIVEN_NAME`, `G_MIDDLE_NAME`, `G_FAMILY_NAME`, `G_LOCALE`, `G_ZONEINFO`: filled from the SSO account at sign-in; nothing reads them yet.
- **Retention:** `XXFND_RETENTION_PKG` and the retention pages, a placeholder until retention is built.

## Changes by release

### Cleanup done (COMMON 108 / KYC 101)

- Removed: authorization `admin-app`, LOV `lov-dff-columns`, table `XXFND_TRANSMISSIONS` (dropped on a database only while it is empty), and the 5 wrapper routines (the install calls `XXFND_SCHEMA_PKG` directly).
- Kept: `XXFND_INTEGRATION_CHANGES_V` is used (read through the configuration tables). `XXFND_DOCUMENT_VERSIONS_V` and `XXFND_QA_HISTORY_V` are kept as application-facing views.
- Page 116 (Notification Delivery) uses the shared LOVs `ENABLED_APPLICATIONS` and `NOTIFICATION_TEMPLATES`.
- COMMON no longer names KYC: the party-details access rule moved to the KYC party package, there is no `KYC` fallback for upload limits, KYC lookups are registered by KYC only, the KYC-dependent tests moved to KYC, and the comments use generic examples.
- Lists, LOVs and authorizations are one file per component.

### Servers and users from APEX (COMMON 109)

- Servers map the workspace's APEX Remote Servers and Web Credentials (listed read-only on Servers); COMMON keeps only the mapping.
- OCI region and namespace are read from the Remote Server URL; the SharePoint / Outlook OAuth token URL comes from an Authentication Remote Server.
- Users: account status (Active / Locked / SSO), failed sign-ins, Lock and Unlock Account.

### Endpoints from REST Source Catalogs (COMMON 110)

- An API call = Remote Server (URL) + Web Credential + REST Source Catalog service (endpoint), all kept in APEX Workspace Utilities.
- A purpose picks a Catalog Service; the call uses the service's endpoint path on the purpose's server, with the server's Web Credential (else the catalog's). Without a catalog service the REST Data Source is used.

### Menu group page, RFI lookups (COMMON 111)

- Clicking a menu group opens its group page (page 100): the group's entries the user may open, as cards. The breadcrumb's group level opens the same page. Works for every application's menu.
- `RFI_STATUS`, `RFI_RECIPIENT_TYPE` and `RFI_CATEGORY` are shared COMMON lookups.
- The `KYC_USER` scheme is retired; every application uses `APP_USER` (KYC must switch: COMMON-ISSUES C18).
- Fix: the release 109 install of `XXFND_SERVERS_V` failed in SQL Developer (a comment ending with `;`).
- Retention stays a placeholder.

### Servers linked to APEX Remote Servers, REST Source Catalogs (COMMON 112)

- A server is linked to its APEX Remote Server; its name and URL are always read from it (a change in Workspace Utilities shows at once). The Web Credential is picked from the workspace's credentials. Type, description and enabled are set when the server is added; state, last call, last test and last error are shown as before.
- The APEX Remote Servers list shows the COMMON server linked to each remote server, or Add (opens the Server form filled in).
- A server has many REST Source Catalogs; a purpose picks its endpoint from the services of its server's catalogs.
- The Server form lists the REST Data Sources of every application in the workspace that use its remote server.
- The Fusion Integration Application route is removed (column dropped).
- Fusion Objects is removed; Fusion endpoints come from the REST Source Catalogs.

### Processes and approval groups (COMMON 113)

- The Process Catalogue lists one row per process (for example KYC case approval, KYC request approval); each process opens its Process page with its approval rules and its approval groups.
- An approval group is a named set of approvers of a process: roles (their active users) and users. A rule level can name a group instead of one role or user; anyone in the group can approve.
- Fixes: the Server form (ORA-00937) and the User form (grid columns) open again.

### Docs structure (release 114 docs)

- Requirements, technical documents and placeholders for the training material per component; summary synced to the Project README.

