# Attachments

COMMON component, module Documents and Records (feature `ATTACHMENTS`).

## Purpose
Document categories, storage, where attachments appear, and the documents of a record of any application (add, view, replace).

## Usage
Pages 130-137: document entities, categories, attachment pages (who may change what, limits), storage per application and category. Pages 47 (Attachments of a record), 48 (replace with a new version) and 49 (Add Documents dialog), opened from an application with the record's entity and key; open to every signed-in user, the application's attachment page registration says who may change.

## Benefit
One document store and one set of rules (types, sizes, permissions) for every application.

## Depends on (objects of these components are named in its files)
applications, platform, security, integrations, reference-data

## Used by (COMMON components)
applications, workflow, reference-data, integrations, my-work, communications, security

## Installation requirements
COMMON (application 135) is installed in schema XXFUSION in the install order of `db/manifest.json` (prerequisites check 00a first; 00b stops an install in the wrong schema). Documents are kept in the database until a server is set up (Integrations > Servers, Storage).

## Application objects
### Pages
- 47 Attachments (`pages/p00047-attachments.apx`)
- 48 Document (`pages/p00048-document.apx`)
- 49 Add Documents (`pages/p00049-add-documents.apx`)
- 130 Document Entities (`pages/p00130-document-entities.apx`)
- 131 Document Entity (`pages/p00131-document-entity.apx`)
- 132 Document Categories (`pages/p00132-document-categories.apx`)
- 133 Document Category (`pages/p00133-document-category.apx`)
- 134 Attachment Pages (`pages/p00134-attachment-pages.apx`)
- 135 Attachment Page (`pages/p00135-attachment-page.apx`)
- 136 Document Storage (`pages/p00136-document-storage.apx`)
- 137 Application Storage (`pages/p00137-storage-rule.apx`)

### Shared components
- `shared-components/lovs.apx`

## Database objects (schema XXFUSION)
- tables: `XXFND_ATTACHED_DOCUMENTS`, `XXFND_ATTACHMENT_BLK_ENTITIES`, `XXFND_ATTACHMENT_BLOCKS`, `XXFND_ATTACHMENT_FUNCTIONS`, `XXFND_DOCUMENTS`, `XXFND_DOCUMENT_CATEGORIES`, `XXFND_DOCUMENT_ENTITIES`, `XXFND_DOCUMENT_FILES`, `XXFND_DOC_CATEGORY_USAGES`, `XXFND_ENTITY_CONTAINERS`, `XXFND_STORAGE_CONFIG`
- views: `XXFND_APP_STORAGE_V`, `XXFND_ATTACHED_DOCUMENTS_V`, `XXFND_DOCUMENT_CATEGORIES_VL`, `XXFND_DOCUMENT_ENTITIES_VL`, `XXFND_DOCUMENT_VERSIONS_V`
- packages: `XXFND_ATTACH_PKG`

## Roles and privileges
Privileges `ATTACHMENTS.<action>` for VIEW, CREATE, MANAGE (VIEW opens its pages, CREATE adds, MANAGE changes and deletes); a page opens with the privilege on the feature it is mapped to. Pages 47 - 49 are the exception: open to every signed-in user (the record and the calling page's registration decide). The former `DOCUMENTS` privileges are retired (COMMON 145).
Roles at install: Common Administrator (COMMON_ADMIN) holds every privilege of an admin feature (19c); other roles get them from the COMMON console.

## How another application uses it
Step by step for an application: `repos/common/docs/components/attachments/app-guide.md`.

1. The application is onboarded (Applications, or its own install with the generic script 00c-onboard-with-common.sql). 2. Its schema gets the grants (SELECT, REFERENCES, EXECUTE - no INSERT, UPDATE or DELETE) and creates synonyms for the COMMON objects (script 00c does both). 3. It registers its rows through the COMMON REGISTER_* routines and changes COMMON data only through COMMON routines (golden rule; no direct SQL). 4. It links to COMMON pages with link type "page in a different application" (`app: COMMON`, same session). 5. Its users get the privileges through roles in the COMMON console.

The application registers its entities, categories and attachment pages (`XXFND_ATTACH_PKG.REGISTER_ENTITY`, `REGISTER_CATEGORY`, `REGISTER_ATTACHMENT_PAGE`; KYC: 18h), adds files with `ADD_FILE` / `ADD_TEXT`, moves them with `MOVE_DOCUMENTS`, and opens COMMON page 47 (Attachments) for a record (link with P47_APP_ALIAS, the source page, region, entity and key; KYC: pages 0 and 211).

### Public routines
- `XXFND_ATTACH_PKG`: ADD_FILE, ADD_FILES, ADD_TEXT, ADD_VERSION, ALLOWED_FILE_TYPES, ASSERT_CHANGE, BLOCK_PERMISSION, CATEGORY_ALLOWED, COPY_ATTACHMENTS, DOWNLOAD, DOWNLOAD_CHECKED, MAX_FILE_SIZE_MB, MOVE_DOCUMENTS, OBJECT_NAME, OBJECT_STORAGE_URL, RECORD_VISIBLE, REGISTER_ATTACHMENT_PAGE, REGISTER_CATEGORY, REGISTER_ENTITY, REMOVE, RESOLVE_STORAGE, SAVE_APP_STORAGE, SAVE_CATEGORY_STORAGE, SAVE_ENTITY_DISPLAY_NAME, STORAGE_APPLICATION, UNREGISTER_APPLICATION, UNREGISTER_ATTACHMENT_PAGE, UNREGISTER_CATEGORY, UNREGISTER_ENTITY, UPDATE_DETAILS, UPLOAD_RULES_TEXT (registration: REGISTER_ATTACHMENT_PAGE, REGISTER_CATEGORY, REGISTER_ENTITY)

## Tests
- in `../../tests/` (whole application)

## Files
See `repos/common/docs/components/attachments/technical.md` (generated on every build): pages, database objects, shared components, configuration and tests.
