# COMMON 153 - Reply to an information request

On top of COMMON 152. Fixes #434. Part of the business feedback on the request flow; the KYC parts (#433, #435) follow in the KYC release.

| Change | Where |
|---|---|
| Screen order: Information Needed, Add Documents, Your Reply, then the request details | page 143 |
| Button "Reply to Information / Documents Request"; after it "Your response was submitted." and Home | page 143 |
| A request for a missing document needs at least one document added in this round (ORA-20512, plain message) | `XXFND_RFI_PKG.RESPOND` |
| Remove-document confirmation and message in plain words | page 47 |

Not in this release (KYC): the action name on the KYC request ("Additional Documents Requested" -> "Upload Additional Documents" / "Add / Update Documents"), the request flow and the Documents tab.
