# KYC 117 - Data tools write to the run log

On top of KYC 116 and COMMON 142.

| Issue | Change |
|---|---|
| #377 | The KYC purge (`XXCMP_PURGE_PKG`) and the sample data (`XXCMP_TEST_DATA_PKG`) write their progress with `XXFND_UTIL_PKG.LOG` instead of DBMS_OUTPUT, so the Data Tools run (COMMON 142) keeps and shows it. |

No table, page or setting change.
