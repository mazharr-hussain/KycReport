# KYC 120 - Add Document works; documents on the last step only

On top of KYC 119.

| Issue | Change |
|---|---|
| #392 | **Add Document did nothing** (KYC 116 and 119): APEX gives a button an internal DOM id, not its name, so the click handler (which looked for the id REQUEST_ATTACHMENTS_ADD) never ran. The button now has the CSS class `kyc-add-documents` and the handler uses it. Checked in a browser with the real `kyc-app.js`: the old code does nothing, the new code asks for the dialog URL and opens the dialog. |
| #392 | **Documents on the last step only:** Add Document, Documents (with Remove) and the Document Checklist are on Create Request step 3 (Review and Submit) only, not on the Counterparty and Questions steps. The request pages (view and approval) keep Documents. |
