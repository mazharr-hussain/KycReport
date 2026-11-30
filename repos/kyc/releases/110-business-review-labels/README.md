# KYC 110 - business review: Home labels and the request list

On top of KYC 109.

| Issue | Change |
|---|---|
| I-120 (#311) | Home: tile titles (Total Department Requests, Department Requests Awaiting Information, Open / Closed Department Requests, My Requests (Total), My Requests Awaiting Information, Requests Awaiting My Approval), button Create KYC Report Request, region My Pending Tasks. |
| I-121 (#312), I-124 (#315) | KYC Requests list: columns renamed (Request ID, Counterparty Name, Counterparty Type, Current Request Status, Awaiting Action From, Last Updated, Case Reference), new columns Age (Days), KYC Risk Score (concluded cases, case viewers only) and Last Action Comments (the latest comment on the request: workflow history, and for case viewers the case notes and decision comments; none for a Draft; `XXCMP_REQUEST_PKG.LAST_ACTION_COMMENT`), the default report in the business order, status labels In Review / Awaiting Information (script 18l, through COMMON's UPDATE_LOOKUP_VALUE), KYC Not Required in purple, button Create KYC Report Request. |

Not in this release: the single Actions column (#313), the question engine (#314), the request documents (#317).
