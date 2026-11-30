# KYC 114 - purge and sample data packages

On top of KYC 113 and COMMON 137.

| Issue | Change |
|---|---|
| #327 | New package `XXCMP_PURGE_PKG`: deletes KYC's transaction data and calls COMMON's `XXFND_PURGE_PKG` for the KYC rows COMMON holds. Dry run by default; ADMIN only, the confirm text, and the COMMON setting Allow data purge. Tested by hand in SQL Workshop. |
| #328 | New package `XXCMP_TEST_DATA_PKG`: sample requests, parties, cases and workflow transactions in many statuses; users picked by role (TEST users first). ADMIN only with a confirm text; run it in parts. Messages in the catalogue (script 20). |

No screen, table or setup change. The COMMON Data Tools page that runs them is #333 (later).
