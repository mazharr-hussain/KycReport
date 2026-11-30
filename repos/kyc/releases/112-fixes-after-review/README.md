# KYC 112 - fixes after the business review

On top of KYC 111.

| Issue | Change |
|---|---|
| #322 | Install from App Builder failed in scripts 18l and 18m (ORA-20130, "values of this lookup type are defined by the system"): an App Builder install runs in an APEX session. Both scripts now run in install mode (switched off again at the end, also on error). |
| #325 | Request Documents (list and Add Document) on every create / edit step and on the request and approval screens. Before, the list was only on 205 / 206 and the button never showed. |
| #326 | The request header shows one badge, not two, for KYC Not Required. |
| #329 | The stages bar is hidden for a new or Draft request (`XXCMP_REQUEST_PKG.STAGE_BAR_SHOWN`) and shown for every other status. |
| #330 | Report Risk Scoring, Age (Days) and Last Action Comments have column definitions, so they are in the default view of the request list. |
| #332 | The list's risk column is named Report Risk Scoring (concluded reports only, as before); Requested By stays. |

Not in this release: the purge and sample-data packages (#327, #328) - they follow the manual tests.

Test: `features/kyc-requests/tests/r105_request_stages_test.sql` (stages bar) and the pipeline's install checks.
