# Attachments - user guide

**What it is for.** Document categories, storage, where attachments appear, and the documents of a record of any application (add, view, replace).

**Who uses it and how.** Pages 130-137: document entities, categories, attachment pages (who may change what, limits), storage per application and category. Pages 47 (Attachments of a record), 48 (replace with a new version) and 49 (Add Documents dialog), opened from an application with the record's entity and key; open to every signed-in user, the application's attachment page registration says who may change.

**Benefit.** One document store and one set of rules (types, sizes, permissions) for every application.

## Before you start

Privileges `ATTACHMENTS.<action>` for VIEW, CREATE, MANAGE (VIEW opens its pages, CREATE adds, MANAGE changes and deletes); a page opens with the privilege on the feature it is mapped to. Pages 47 - 49 are the exception: open to every signed-in user (the record and the calling page's registration decide). The former `DOCUMENTS` privileges are retired (COMMON 145).
Roles at install: Common Administrator (COMMON_ADMIN) holds every privilege of an admin feature (19c); other roles get them from the COMMON console.

## Step by step

### Attachments (page 47)

The documents of one record of any application (the application opens this page with its alias, page, region, entity and key): download or view, add, replace with a new version, remove. Who may change them here is the calling page's attachment registration (Documents and Records > Attachment Pages); the record must be one you may see.

*This page is opened for a record from the application that owns the record.*

### Document (page 48)

Replace a document of the record with a new version (the earlier versions are kept). New documents are added with Add Document on the Attachments page.

*This page is opened for a record from the application that owns the record.*

### Add Documents (page 49)

Add one or several files of one category to a record of any application without leaving the calling page. The calling application opens this page as a dialog (its alias, page, region, entity and key); the dialog closes when the files are kept and the calling page refreshes its documents. Who may add here is the calling page's attachment registration (Documents and Records > Attachment Pages).

*This page is opened from another page (a dialog); it is not opened from the menu.*

### Document Entities (page 130)

Business records that can carry attachments and run workflows (FND_DOCUMENT_ENTITIES).

### Document Entity (page 131)

Register a table so its rows can carry attachments.

*This page is opened from another page (a dialog); it is not opened from the menu.*

### Document Categories (page 132)

See the feature purpose above.

### Document Category (page 133)

A kind of document (FND_DOCUMENT_CATEGORIES).

*This page is opened from another page (a dialog); it is not opened from the menu.*

### Attachment Pages (page 134)

EBS attachment functions: which page regions show attachments, for which entity, and what users may do.

### Attachment Page (page 135)

Register a page, its attachment regions, the entity each region shows and the user's rights. No categories listed means every category is offered.

### Document Storage (page 136)

Where each application keeps its documents (release 86): a storage server of the workspace (OCI Object Storage, SharePoint, UCM) with the application's site and library, bucket or security group, and folder; each category may override them. Without a server, or while the setup is incomplete, documents are kept in the database. Open an application to change its storage.

### Application Storage (page 137)

The one storage editor of an application (release 86; P137_APPLICATION_CODE, opened from the Storage tab and from the application journey). Application default: a storage server of the workspace with the application's site and document library (SharePoint), bucket (OCI Object Storage) or security group, account and document type (UCM), and the folder; no server = the database. Categories: every field may override the application's (empty = as the application; the server may be another one, or Database). Folder tokens: #CATEGORY#, #ENTITY_NAME#, #PK1_VALUE#, #YYYY#; default /#CATEGORY#/#ENTITY_NAME#/#PK1_VALUE#. While the setup is incomplete the documents are kept in the database (state "INCOMPLETE - using database"); documents already stored keep their place.

*This page is opened from another page (a dialog); it is not opened from the menu.*

## More

Video and subtitles: `video.md`, `subtitles.vtt`. For developers of another application: `app-guide.md`.
