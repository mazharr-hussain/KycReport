# Data Purge

COMMON component (no screen). Package `XXFND_PURGE_PKG`.

## Purpose
Removes one application's transaction data held by COMMON (information requests, communications, notifications, approval transactions, documents of the records it names, audit rows of the tables it names, open workflows and tasks) when a test environment is reset.

## Usage
Called by the application's own purge package (KYC: `XXCMP_PURGE_PKG`); can also be called directly by the database user ADMIN. `P_DRY_RUN` defaults to `Y` (tries everything, prints the rows per step, rolls back). `P_CONFIRM` must be `DELETE ALL <APPLICATION CODE> DATA`. The setting **Allow data purge** (lookup `XXFND_DATA_TOOLS`, off by default) must be enabled; script 41f.

## Benefit
One tested clean-up routine for every application; an application never deletes COMMON rows with its own SQL.

## Depends on (objects of these components are named in its files)
information-requests, notifications, change-approvals, attachments, documents, audit-log, workflow-monitor

## Used by
Application purge packages (KYC).

## Installation requirements
Installed with COMMON in schema XXFUSION (`db/manifest.json`, script 41e). Applications are granted EXECUTE only.
