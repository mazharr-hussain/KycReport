# Platform - user guide

**What it is for.** How the platform is used and what it holds: activity and performance of every application, the live data model, the data tools (delete an application's test data, create sample data), the purge of COMMON's transaction data of one application, the audit log and the retention policies.

**Who uses it and how.** Page 170 (Platform Activity: page views, top users, errors, page performance), 175 / 176 / 177 (Data Model: objects, one object, the diagram), 178 (Data Tools: choose an application and one of its registered tools, dry run or real run), 111 (Audit Log), 112 (Retention Policies: a message only until retention is built). The purge (`XXFND_PURGE_PKG`) is called by the application's own purge package (KYC: `XXCMP_PURGE_PKG`) or by the Data Tools page; it has no screen.

**Benefit.** One place for IT to see how the platform runs, to reset test environments safely, and to read the audit trail; an application never deletes COMMON rows with its own SQL.

## Before you start

Privileges `PLATFORM_ACTIVITY.<action>` for VIEW and MANAGE (one set for the whole feature, administrators only; VIEW opens the pages, MANAGE changes the data model setup and runs the data tools). The earlier `DATA_MODEL`, `DATA_TOOLS`, `AUDIT_LOG` and `RETENTION` privileges are retired (COMMON 145).
Roles at install: Common Administrator (COMMON_ADMIN) holds every privilege of an admin feature (19c); other roles get them from the COMMON console.

## Step by step

### Audit Log (page 111)

Append-only history of configuration changes.

### Retention (page 112)

Retention is not active yet: no record is flagged, archived or deleted, and no policy applies. When it is built, each policy will send records to a review stage first, then archive or delete them as configured.

### Platform Activity (page 170)

How every registered application is used, from the APEX activity log (last 30 days): page views, the people who use it most, the errors and the slowest pages.

### Data Model (page 175)

The database objects of a registered application, read live from the database dictionary: tables, views, packages, types, sequences and triggers. Choose the application; open an object for its columns, keys, indexes, routines, grants and dependencies, or open the diagram. An application's objects are those of its schema whose name starts with its object prefix (no prefix: every object of the schema).

### Database Object (page 176)

One database object of the application: its columns, constraints, indexes and triggers (tables), its procedures and functions with their parameters (packages), its attributes (types), the grants on it, and the objects it uses and that use it. Every object name opens that object.

### Data Model Diagram (page 177)

The entity-relationship diagram of the application's tables, read live from the database dictionary. Each table shows only its key columns (primary key, foreign keys, unique and indexed columns). Choose a group to see its tables, or a table to see it with the tables it refers to and the tables that refer to it; with neither, every table and foreign key of the application.

### Data Tools (page 178)

Run an application's data tools - delete its test data, create sample data. The applications register their tools; a run is checked (privilege, confirm text, the setting the tool needs), queued and run by a job, and kept with its output.

### Help (page 187)

The guide, the step-by-step manual and the video of the page you were on, then those of the whole application. Open it from **Help** in the navigation bar. Everyone who is signed in may read it.

### Help Material (page 188)

The guides, manuals and video links shown by Help, per application and page (page 0 = the whole application). **Add Material** adds one; select a title to change or delete it (Platform - Manage). Videos are links, never files. New or updated training material needs no application release.

### Help Material Form (page 189)

One guide, manual or video: the application, the page, the kind, a title and the text (up to 4000 characters, new lines are kept) or the link of the video, the order and whether it is shown.

*This page is opened from another page (a dialog); it is not opened from the menu.*

## More

Video and subtitles: `video.md`, `subtitles.vtt`. For developers of another application: `app-guide.md`.
