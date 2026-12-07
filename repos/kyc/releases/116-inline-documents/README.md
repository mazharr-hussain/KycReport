# KYC 116 - Inline documents, after Submit / Respond

On top of KYC 115 and COMMON 140.

| Issue | Change |
|---|---|
| #360 | After Submit and after Respond the user goes to the KYC Requests list with the message ("The request is submitted for KYC report", "KYC is not needed. Kindly proceed.", "Your answer was sent ...") instead of staying on the request. |
| #346 | Add Document on the create / edit steps opens COMMON's Add Documents dialog (COMMON 140, page 49) over the same page: category, several files, the dialog closes and Request Documents refreshes. No page change. New hidden region and item hold the dialog URL; `kyc-app.js` opens it. |
| #356 | The Document Checklist (mandatory documents, Present / Missing) now also shows to the requester on the create / edit steps (201-204); on 205 / 206 it stays for users with the Cases View privilege. |

Not in this release: remove / replace of the requester's own files while the request is a draft (separate follow-up).
