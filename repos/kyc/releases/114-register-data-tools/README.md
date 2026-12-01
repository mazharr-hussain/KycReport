# KYC 114 - the Data Tools page lists KYC's two tools

On top of KYC 113 and COMMON 139.

| Issue | Change |
|---|---|
| #341 | KYC registers its tools with COMMON's Data Tools page (script 20, part 2): Delete KYC data (`XXCMP_PURGE_PKG`, dry run supported, setting Allow data purge) and Create KYC sample data (`XXCMP_TEST_DATA_PKG`, setting Allow sample data, option: the scenarios). COMMON's schema is granted EXECUTE on the two packages, since the page runs a tool in a job. The sample data package accepts a run authorised by the page as well as the database user ADMIN. |

Nothing runs until an administrator enables the setting of the tool (Lookups, Data Tools Settings) and types the confirmation text on the page.
