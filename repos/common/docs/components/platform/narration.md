# Platform - narration (voice-over script)

Video: `platform.mp4`, 1 min 23 s. One scene per page; the time is where the scene starts.

**00:00** Platform. How the platform is used and what it holds: activity and performance of every application, the live data model, the data tools (delete an application's test data, create sample data), the purge of COMMON's transaction data of one application, the audit log and the retention policies. One place for IT to see how the platform runs, to reset test environments safely, and to read the audit trail; an application never deletes COMMON rows with its own SQL.

**00:04** Page 111, Audit Log. Append-only history of configuration changes.

**00:12** Page 112, Retention. Retention is not active yet: no record is flagged, archived or deleted, and no policy applies. When it is built, each policy will send records to a review stage first, then archive or delete them as configured.

**00:20** Page 170, Platform Activity. How every registered application is used, from the APEX activity log (last 30 days): page views, the people who use it most, the errors and the slowest pages.

**00:28** Page 175, Data Model. The database objects of a registered application, read live from the database dictionary: tables, views, packages, types, sequences and triggers.

**00:36** Page 176, Database Object. One database object of the application: its columns, constraints, indexes and triggers (tables), its procedures and functions with their parameters (packages), its attributes (types), the grants on it, and the objects it uses and that use it.

**00:44** Page 177, Data Model Diagram. The entity-relationship diagram of the application's tables, read live from the database dictionary. Each table shows only its key columns (primary key, foreign keys, unique and indexed columns).

**00:52** Page 178, Data Tools. Run an application's data tools - delete its test data, create sample data. The applications register their tools; a run is checked (privilege, confirm text, the setting the tool needs), queued and run by a job, and kept with its output.

**01:00** Page 187, Help. The guide, the step-by-step manual and the video of the page you were on (and of the whole application). A video kept in the database plays right here. Any application opens this page from the Help entry of its navigation bar.

**01:08** Page 188, Help Material. The guides, step-by-step manuals and video links shown by the Help entry of the navigation bar, for a page of an application or for the whole application. Add or change material here - new training material needs no application release.

**01:16** How another application uses it. 1. Your data model. 2. Data tools (reset a test environment, sample data). 3. Purge COMMON's rows of your application. 4. Audit.
