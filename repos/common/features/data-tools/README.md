# Data Tools

COMMON component, module Platform (feature `DATA_TOOLS`).

## Purpose
Run an application's data tools - delete its test data, create sample data - from the COMMON app.

## Usage
Page 178 (Platform > Data Tools): choose the application and the tool, the mode (dry run or run for real), the options and the confirmation text, then Run. The run is checked, queued and run by a job; the Runs list shows its status and output. Applications register their tools with `XXFND_DATA_TOOL_PKG.REGISTER_TOOL` (KYC: purge and sample data).

## Benefit
One screen and one set of guards (privilege, confirm text, the settings Allow data purge / Allow sample data, one run at a time) for every application's data tools; every run is kept with who ran it and what it printed.

## Depends on (objects of these components are named in its files)
applications, lookups, roles-privileges, data-purge, audit-log

## Used by (COMMON components)
data-purge (an authorised run replaces the database user ADMIN)

## Installation requirements
COMMON (application 135) is installed in schema XXFUSION in the install order of `db/manifest.json` (script 41g).

## Application objects
### Pages
- 178 Data Tools (`pages/p00178-data-tools.apx`)
