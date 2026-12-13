# KYC 122 - Master-data forms: Save as Draft and Submit

On top of KYC 121. Needs COMMON 149 (merged) and COMMON 150 (#428) for Submit of the answers of a question. Fixes #419 and #418.

| Issue | Change |
|---|---|
| #419 | Mandatory Document Rule (139): Save as Draft / Submit / Resubmit / Save by status, Delete for draft or rejected only; Submit calls COMMON `SUBMIT_CHANGE` (approval on = pending + workflow, off = approved at once). Question (162): Create / Save become Save as Draft; "Submit Answer Changes for Approval" becomes Submit and calls `SUBMIT_CHANGE` (the answers are one approval unit). The maker-checker triggers of the rules and answer options pass the table name, so an approval switched off in COMMON applies. |
| #418 | About (10010): below the text, four reports of the signed-in user - Your Details, Your Roles, Your Privileges, Your Data Access - from COMMON's views (`XXFND_USERS`, `XXFND_USER_ROLES_V`, `XXFND_USER_ROLE_TREE_V` with the role privileges, features, `XXFND_USER_DATA_ACCESS_V`). |

## Files
`features/home/pages/p10010-about.apx`, `features/kyc-rules/pages/p00139-mandatory-document-rule.apx`, `p00162-question.apx`, the triggers `xxcmp_attachment_rules_mc` and `xxcmp_answer_options_mc`, `docs/components/kyc-rules/requirements.md`.

## Install / upgrade
Two triggers are re-created (idempotent); no table or data change.

## Not covered offline
The browser flow of the buttons (approval on starts the workflow) needs an APEX session: checked in the pipeline's browser job.
