# Data Tools

KYC component (no screen). Packages `XXCMP_PURGE_PKG` and `XXCMP_TEST_DATA_PKG`.

## Purpose
Reset a test environment: delete KYC's transaction data, and create sample requests, parties and cases in many statuses with their workflow transactions.

## Usage
Run by the database user ADMIN (SQL Workshop). `XXCMP_PURGE_PKG.PURGE_DATA(p_confirm => 'DELETE ALL KYC DATA', p_dry_run => 'Y')` (dry run by default; `'N'` deletes). It needs the COMMON setting Allow data purge to be enabled. `XXCMP_TEST_DATA_PKG.CREATE_SAMPLE_DATA(p_confirm => 'CREATE SAMPLE KYC DATA', p_scenarios => 'ALL')`; run it in parts (see the package header).

## Benefit
One tested clean-up and one sample data set for every test environment; KYC never deletes COMMON rows with its own SQL (COMMON's `XXFND_PURGE_PKG` does).

## Depends on (objects of these components are named in its files)
kyc-requests, parties, cases, monitoring; COMMON: XXFND_PURGE_PKG, XXFND_ERROR_PKG

## Used by
Administrators of test environments (later the COMMON Data Tools page, #333).

## Installation requirements
KYC (application 134) in schema XXCUS after COMMON 137 (`db/manifest.json`, script 20).
