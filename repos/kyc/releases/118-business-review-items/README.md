# KYC 118 - Business review items

On top of KYC 117 and COMMON 144.

| Issue | Change |
|---|---|
| #347 | Home tiles that wait for the user's action turn red above 0 (My Requests Awaiting Information, Requests Awaiting My Approval, Information requested from me). |
| #348 | Requesting department: the user's own, fixed; changeable only by a user with several departments or Compliance. |
| #352 | My Tasks removed from the KYC side menu (script 18i, once; an administrator may show it again). |
| #353 | KYC Requests: Age (Days) is the days since creation; the former Age is Action Pending For (Days). |
| #354 | Status labels: Submitted = Under Document Review, Under Review = Under Report Production (script 18l; codes unchanged). |
| #355 | Question answers are drop downs (KYC Question template, kyc-app.js, css). |
| #357 | Date fields: date picker with month and year pickers, 01-01-1900 to today (expiry dates: no upper limit). |
| #361 | The New Requests bulk assignment (and its Home tile) is removed. |
| #362 | One Documents section for requesters; Party Documents only for Compliance. |
| Documents | The requester can remove a document on the create / edit steps while the request is editable (application process REMOVE_REQUEST_DOCUMENT). Replace = remove and add again. |
| Autosave | Already in place for Next / Previous / Save as Draft on steps 2 and 3; Add Document opens a dialog (KYC 116), so nothing is lost. |
| #381 | Sample data: a session that cannot be ended is written to the run log instead of being ignored (WHEN OTHERS THEN NULL removed). |

Not changed: the SyntaxError message on the date field (no reproduction yet).
