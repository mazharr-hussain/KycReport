# Attachments - requirements (COMMON)

Functional requirements of the component. Source of truth: this file (changed in the same PR as the code); the
application summary is `repos/common/docs/README.md`.

## Attachments setup

- **Purpose:** document categories, storage and where attachments appear.
- **What it does:** defines document entities, categories, attachment pages (who may change what, size and type limits) and storage per application and category (database or OCI Object Storage).
- **Why:** one document store and one set of rules for every application.

* **How it works:** an application registers which records take documents and where; uploads go to the store set for that application and category.
* **How it's built:** *APEX:* interactive grids, forms, REST calls to Object Storage (`APEX_WEB_SERVICE`). *Custom:* `XXFND_ATTACH_PKG`, 11 tables, 5 views.

- **DB objects:** *Own:* Tables: XXFND\_ATTACHED\_DOCUMENTS, XXFND\_ATTACHMENT\_BLK\_ENTITIES, XXFND\_ATTACHMENT\_BLOCKS, XXFND\_ATTACHMENT\_FUNCTIONS, XXFND\_DOCUMENTS, XXFND\_DOCUMENT\_CATEGORIES, XXFND\_DOCUMENT\_ENTITIES, XXFND\_DOCUMENT\_FILES, XXFND\_DOC\_CATEGORY\_USAGES, XXFND\_ENTITY\_CONTAINERS, XXFND\_STORAGE\_CONFIG; Views: XXFND\_APP\_STORAGE\_V, XXFND\_ATTACHED\_DOCUMENTS\_V, XXFND\_DOCUMENT\_CATEGORIES\_VL, XXFND\_DOCUMENT\_ENTITIES\_VL, XXFND\_DOCUMENT\_VERSIONS\_V; Packages: XXFND\_ATTACH\_PKG. *Uses:* XXFND\_LOOKUP\_PKG, XXFND\_LOOKUP\_VALUES\_VL, XXFND\_SERVERS, XXFND\_SERVERS\_V, XXFND\_SETUP\_COLUMNS\_V, XXFND\_SETUP\_TABLES\_V.

* **Shared components:** App items: G\_ADMIN\_APP, G\_ADMIN\_LOCK; Authorizations: page-create, page-manage, page-submit, page-view; Breadcrumb: breadcrumb; LOVs: lov-applications, lov-categories, lov-doc-datatype, lov-entities; Lists: administration; Page groups: administration.

## Documents of a record (merged from the former Documents component)

- **Purpose:** the documents of a record of any application.
- **What it does:** adds (page 49, one or several files), views and replaces (page 48, new version) a record's documents, with versions, opened from the application with the record's entity and key (page 47).
- **Why:** applications need no document screens of their own.

* **How it works:** the application opens the COMMON page with the record's entity and key; COMMON checks the record's rules and shows its documents. The calling page's attachment registration decides who may add, replace or remove.
* **How it's built:** *APEX:* modal dialog page, reports, file upload. *Custom:* `XXFND_ATTACH_PKG` (ADD_FILE, ADD_FILES, ADD_VERSION).

- **DB objects:** *Own:* none beyond the Attachments objects above.
- **Privileges:** one set, `ATTACHMENTS` (VIEW, CREATE, MANAGE), for pages 47 - 49 and 130 - 137. Pages 47 - 49 stay open to every signed-in user (they check the record and the calling page's registration, not a privilege).

## Change - Cleanup done (COMMON 108 / KYC 101)

- Removed: authorization `admin-app`, LOV `lov-dff-columns`, table `XXFND_TRANSMISSIONS` (dropped on a database only while it is empty), and the 5 wrapper routines (the install calls `XXFND_SCHEMA_PKG` directly).
- Kept: `XXFND_INTEGRATION_CHANGES_V` is used (read through the configuration tables). `XXFND_DOCUMENT_VERSIONS_V` and `XXFND_QA_HISTORY_V` are kept as application-facing views.
- Page 116 (Notification Delivery) uses the shared LOVs `ENABLED_APPLICATIONS` and `NOTIFICATION_TEMPLATES`.
- COMMON no longer names KYC: the party-details access rule moved to the KYC party package, there is no `KYC` fallback for upload limits, KYC lookups are registered by KYC only, the KYC-dependent tests moved to KYC, and the comments use generic examples.
- Lists, LOVs and authorizations are one file per component.

## Change - Feature structure (COMMON 145, #395)

- The Documents component is part of Attachments: pages 47 (Attachments of a record), 48 (Document) and 49 (Add Documents) are in this feature; its requirements are the section above. No page number, name or alias changed.
- Page 47 Add Document opens the Add Documents dialog (page 49) and refreshes the list when it closes. The file name is the title of a new document.
- Page 48 only replaces a document with a new version (the Category item and the add branch are gone).
- The privilege set `DOCUMENTS` is retired; pages 47 - 49 belong to `ATTACHMENTS` (upgrade script 42/01). No code checked `DOCUMENTS`; the pages are open to every signed-in user as before.

## Change - Several files at once, inline (COMMON 140, #359, #363)

- Page 49 Add Documents is a dialog any application opens over its own page: the user chooses a category and one or several files (optional issue and expiry dates), all are kept in one step (`XXFND_ATTACH_PKG.ADD_FILES`, all or none), the dialog closes and the calling page refreshes its documents. No page change.
- The calling page's attachment registration decides who may add (same rule as page 47); category and file rules apply to every file.

## Change - Replace as a dialog (COMMON 147, #412)

- Page 48 (Document: replace with a new version) is a modal dialog like page 49: the calling page opens it, Save closes it and the calling page refreshes its documents (page 47 refreshes on any dialog it opened). An application can offer Replace inline. The calling page's attachment registration still decides who may replace.


## Change - Add Documents categories follow the user's roles (COMMON 149)

- Documents follow the record: a user whose role gives access to the calling page's feature (any level) sees the categories in Add Documents and the record's documents. No separate documents privilege.
- The list shows the calling application's categories and COMMON's shared ones. A user without a role for the page sees COMMON's shared ones only. A page that is not registered to a feature has no role rule.
- No category for the page: the dialog says so and the Add button is hidden.

## Change - Add Documents dates only when needed (COMMON 149)

- By default the dialog has Category and Files (several files) only.
- Issue Date shows for a category that expires or has a maximum age; Expiry Date for a category that expires. Another field added later follows the same rule.

## Change - Dates are optional (COMMON 152)

- None of the dates in Add Documents is mandatory, for every category. A date that is entered is still checked (not expired; not older than the category's maximum age).
- Add Documents (page 49) is as exported from the working instance: Category is a select list; Issue Date shows for a category that expires or has a maximum age, Expiry Date for a category that expires.

## Change - Friendlier remove message (COMMON 153, #434)
- Removing a document asks "Remove this document? It will no longer be listed for this record." and confirms with "The document was removed."
