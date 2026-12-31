# Platform - training manual

## Goal

How the platform is used and what it holds: activity and performance of every application, the live data model, the data tools (delete an application's test data, create sample data), the purge of COMMON's transaction data of one application, the audit log and the retention policies.

## Before the course

- A user with the privileges of this feature (see the user guide) and, for record pages, a record of an application that uses it.
- About 5 minutes per page.

## Exercises

1. Open **Audit Log** (page 111). Append-only history of configuration changes. Say in your own words what the page is for, and what you can do on it.
2. Open **Retention** (page 112). Retention is not active yet: no record is flagged, archived or deleted, and no policy applies. Say in your own words what the page is for, and what you can do on it.
3. Open **Platform Activity** (page 170). How every registered application is used, from the APEX activity log (last 30 days): page views, the people who use it most, the errors and the slowest pages. Say in your own words what the page is for, and what you can do on it.
4. Open **Data Model** (page 175). The database objects of a registered application, read live from the database dictionary: tables, views, packages, types, sequences and triggers. Say in your own words what the page is for, and what you can do on it.
5. Open **Database Object** (page 176). One database object of the application: its columns, constraints, indexes and triggers (tables), its procedures and functions with their parameters (packages), its attributes (types), the grants on it, and the objects it uses and that use it. Say in your own words what the page is for, and what you can do on it.
6. Open **Data Model Diagram** (page 177). The entity-relationship diagram of the application's tables, read live from the database dictionary. Say in your own words what the page is for, and what you can do on it.
7. Open **Data Tools** (page 178). Run an application's data tools - delete its test data, create sample data. Say in your own words what the page is for, and what you can do on it.
8. Open **Help** (page 187). The guide, the step-by-step manual and the video of the page you were on (and of the whole application). Say in your own words what the page is for, and what you can do on it.
9. Open **Help Material** (page 188). The guides, step-by-step manuals and video links shown by the Help entry of the navigation bar, for a page of an application or for the whole application. Say in your own words what the page is for, and what you can do on it.
10. Open **Help Material** (page 189). One guide, manual or video of the Help entry: the application, the page (0 = the whole application), a title and the text (or, for a video, an uploaded file kept in the database and played from there, and/or a link). Say in your own words what the page is for, and what you can do on it.

## Check yourself

1. What is Platform for? (Answer: How the platform is used and what it holds: activity and performance of every application, the live data model, the data tools (delete an application's test data, create sample data), the purge of COMMON's transaction data of one application, the audit log and the retention policies.)
2. Who may use it? (Answer: see the privileges in the user guide; the data you see is limited by your role.)
3. How does another application start to use it? (Answer: see `app-guide.md`.)
