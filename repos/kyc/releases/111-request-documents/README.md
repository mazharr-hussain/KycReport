# KYC 110 - request documents

On top of KYC 110.

| Issue | Change |
|---|---|
| I-125 (#317) | Documents attached on the Create Request review page (203) belong to the request (attachment block `request_attachments`, already registered); the party documents region and its Add Document button are no longer on 203. When the request is Approved or closed as KYC Not Required, `XXCMP_REQUEST_PKG.COPY_DOCUMENTS_TO_PARTY` copies the request's documents to the party through COMMON's `XXFND_ATTACH_PKG.COPY_ATTACHMENTS` (the files are shared, the request keeps its list); a rejected or cancelled request copies nothing. The case's mandatory document verification (`XXCMP_CASE_PKG`) counts the request's documents too. |

Test: `features/kyc-requests/tests/r105_request_stages_test.sql` (copy on approval, none on rejection).
Existing documents on parties stay; no database script.
