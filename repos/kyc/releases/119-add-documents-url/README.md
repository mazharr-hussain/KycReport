# KYC 119 - Add Document opens the dialog

On top of KYC 118.

| Issue | Change |
|---|---|
| #390, #346 | Add Document did nothing on the dev system: the click read the dialog URL from a hidden item and stopped silently when it was empty. The URL now comes from a new application process `GET_ADD_DOCS_URL` (only while the request can be edited and the page registration allows adding); when there is none, or the call fails, a message says so. The hidden item and its region are removed. |
