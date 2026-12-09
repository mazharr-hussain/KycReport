# Data Tools - requirements (COMMON)

Functional requirements of the component. Source of truth: this file (changed in the same PR as the code); the
application summary is `repos/common/docs/README.md`.

## Data Tools

- **Purpose:** run an application's data tools (delete its test data, create sample data) from the COMMON app, safely and traceably.
- **What it does:** page 178 (Platform > Data Tools). The administrator chooses an application and one of its registered tools, the mode (dry run or run for real), options and the confirmation text. The run is checked, queued and run by a job outside the page; the Runs list shows each run (who, when, status) and its output.
- **Why:** test environments are reset and filled without SQL access, and no run happens by accident.

* **Guards:** privilege Data Tools - Manage; the confirmation text of the tool (for example DELETE ALL KYC DATA); the setting the tool needs enabled (Allow data purge, Allow sample data - Lookups, Data Tools Settings; off until an administrator enables them); one run per application at a time. The purge also accepts only ADMIN or a run authorised by this page.
* **Registration:** an application registers its own tools (call block, confirm text, setting, whether a dry run exists); COMMON never names an application's package. KYC registers Purge and Sample Data.
* **How it's built:** *APEX:* one page (select lists, a classic report, a read-only text area). *Custom:* `XXFND_DATA_TOOL_PKG`, 2 tables (`XXFND_DATA_TOOLS`, `XXFND_DATA_TOOL_RUNS`), a scheduler job per run.

- **DB objects:** *Own:* Tables: XXFND\_DATA\_TOOLS, XXFND\_DATA\_TOOL\_RUNS; Packages: XXFND\_DATA\_TOOL\_PKG. *Uses:* XXFND\_APPLICATIONS, XXFND\_LOOKUP\_VALUES, XXFND\_PRIVILEGE\_PKG, XXFND\_ERROR\_PKG.

## Change - Run log (COMMON 142, #375)

- A tool writes its progress with `XXFND_UTIL_PKG.LOG`; the run keeps that text (Runs list, output). DBMS_OUTPUT is no longer read.
- The run's status rows are saved on their own (autonomous), and the tool runs in one transaction of its own: saved when it ends, rolled back when it fails.

## Change - Page error fixed (COMMON 144, #387)

- Choosing an application and a tool no longer fails: the Dry run and Options items are shown by SQL conditions.
