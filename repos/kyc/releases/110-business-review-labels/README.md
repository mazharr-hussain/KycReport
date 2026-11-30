# KYC 110 - business review: Home labels, the request list and request documents

On top of KYC 109.

| Issue | Change |
|---|---|
| I-120 (#311) | Home: tile titles (Total Department Requests, Department Requests Awaiting Information, Open / Closed Department Requests, My Requests (Total), My Requests Awaiting Information, Requests Awaiting My Approval), button Create KYC Report Request, region My Pending Tasks. |
| I-121 (#312), I-124 (#315) | KYC Requests list: columns renamed (Request ID, Counterparty Name, Counterparty Type, Current Request Status, Awaiting Action From, Last Updated, Case Reference), new columns Age (Days), KYC Risk Score (concluded cases, case viewers only) and Last Action Comments (the latest comment on the request: workflow history, and for case viewers the case notes and decision comments; none for a Draft; `XXCMP_REQUEST_PKG.LAST_ACTION_COMMENT`), the default report in the business order, status labels In Review / Awaiting Information (script 18l, through COMMON's UPDATE_LOOKUP_VALUE), KYC Not Required in purple, button Create KYC Report Request. |
| I-125 (#317) | Documents attached on the Create Request review page (203) belong to the request (attachment block `request_attachments`, already registered); the party documents region and its Add Document button are no longer on 203. When the request is Approved or closed as KYC Not Required, `XXCMP_REQUEST_PKG.COPY_DOCUMENTS_TO_PARTY` copies the request's documents to the party through COMMON's `XXFND_ATTACH_PKG.COPY_ATTACHMENTS` (the files are shared, the request keeps its list); a rejected or cancelled request copies nothing. The case's mandatory document verification (`XXCMP_CASE_PKG`) counts the request's documents too. Test: `r105_request_stages_test.sql`. |

Not in this release: the single Actions column (#313), the question engine (#314).
