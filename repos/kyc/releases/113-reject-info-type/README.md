# KYC 113 - Reject and Request Information type; purge and sample data packages

On top of KYC 112 and COMMON 137.

| Issue | Change |
|---|---|
| #334 | On the approval task page (206) the Reject dialog asks, like Request for Information, what the requester must provide: Additional Documents, Clarification or Update (required). Defaults: Request for Information = Additional Documents, Reject = Update. The type is kept with the request and shown in the requester's Actions column on the request list, for Awaiting Information and for Rejected requests. |
| #327 | New package `XXCMP_PURGE_PKG`: deletes KYC's transaction data and calls COMMON's `XXFND_PURGE_PKG` for the KYC rows COMMON holds. Dry run by default; ADMIN only, the confirm text, and the COMMON setting Allow data purge. Tested by hand in SQL Workshop. |
| #328 | New package `XXCMP_TEST_DATA_PKG`: sample requests, parties, cases and workflow transactions in many statuses; users picked by role (TEST users first). ADMIN only with a confirm text; run it in parts. Messages in the catalogue (script 20). |

Not changed: Assign (it already asks for the contributor). No screen or table change for the two packages; the COMMON Data Tools page that runs them is #333 (later). Needs COMMON 137 (PR #324) deployed first.
