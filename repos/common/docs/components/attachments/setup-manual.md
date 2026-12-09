# Attachments - setup manual

## Installation requirements

COMMON (application 135) is installed in schema XXFUSION in the install order of `db/manifest.json` (prerequisites check 00a first; 00b stops an install in the wrong schema). Documents are kept in the database until a server is set up (Integrations > Servers, Storage).

## Roles and privileges

Privileges `ATTACHMENTS.<action>` for VIEW, CREATE, MANAGE (VIEW opens its pages, CREATE adds, MANAGE changes and deletes); a page opens with the privilege on the feature it is mapped to. Pages 47 - 49 are the exception: open to every signed-in user (the record and the calling page's registration decide). The former `DOCUMENTS` privileges are retired (COMMON 145).
Roles at install: Common Administrator (COMMON_ADMIN) holds every privilege of an admin feature (19c); other roles get them from the COMMON console.

## Pages

- 47 Attachments
- 48 Document
- 49 Add Documents
- 130 Document Entities
- 131 Document Entity
- 132 Document Categories
- 133 Document Category
- 134 Attachment Pages
- 135 Attachment Page
- 136 Document Storage
- 137 Application Storage

## Database objects

- tables: `XXFND_ATTACHED_DOCUMENTS`, `XXFND_ATTACHMENT_BLK_ENTITIES`, `XXFND_ATTACHMENT_BLOCKS`, `XXFND_ATTACHMENT_FUNCTIONS`, `XXFND_DOCUMENTS`, `XXFND_DOCUMENT_CATEGORIES`, `XXFND_DOCUMENT_ENTITIES`, `XXFND_DOCUMENT_FILES`, `XXFND_DOC_CATEGORY_USAGES`, `XXFND_ENTITY_CONTAINERS`, `XXFND_STORAGE_CONFIG`
- views: `XXFND_APP_STORAGE_V`, `XXFND_ATTACHED_DOCUMENTS_V`, `XXFND_DOCUMENT_CATEGORIES_VL`, `XXFND_DOCUMENT_ENTITIES_VL`, `XXFND_DOCUMENT_VERSIONS_V`
- packages: `XXFND_ATTACH_PKG`

## Connecting an application

See `app-guide.md` (what to register and how to link to the pages).
