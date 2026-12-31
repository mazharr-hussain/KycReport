# Kyc Requests - requirements (KYC)

Functional requirements of the component. Source of truth: this file (changed in the same PR as the code); the
application summary is `repos/kyc/docs/README.md`. Open KYC items are on the "KYC Application" board.

## Kyc Requests

- **Purpose:** Requesting departments ask for KYC on a counterparty.
- **What it does:** 200 lists requests; 201-204 create a request (counterparty, risk screening, party details, review and submit); 205 shows a request; 206 is the approval task page.
- **Why:** One intake that screens risk, avoids duplicate counterparties and routes to approval.

## KYC 105 - request stages
- **Stages:** Draft > Submitted > Under Review > In Approval > Approved; also Information Needed, KYC Not Required (closed), Rejected, Cancelled. The request is the parent of the case: the case's progress updates the request stage.
- **Create Request:** 201 request (Requesting Department, Requesting Country, Business Relationship, Business Justification - optional) and party, in two columns, no duplicate check; 204 the screening questions on one page; 203 review (request, party, answers, documents - mandatory) and submit; on submit a popup says KYC is required (submitted for the KYC report) or not required (closed).
- **Assign (206):** L1 assigns a request to a contributor one at a time on its approval task screen, which opens the case; Approve / Add Approver are hidden. (KYC 118: the New Requests bulk assignment on KYC Requests is removed.)
- **Header card:** the requester sees KYC Required / Not Required; the score only for case viewers.

## KYC 107 - cancel after submit
- **Who and when:** the requester can cancel their own request from submission until it is decided: Draft, Submitted, Under Review, In Approval, Information Needed (Rejected as before). An Approved request, one whose case was approved or rejected, and a request already Cancelled cannot be cancelled.
- **Where:** KYC Requests (200) shows a Cancel action on the requester's own Submitted, Under Review or In Approval requests (Draft and Information Needed cancel on the edit screen, as before), with a confirmation.
- **What happens:** the request's workflow and tasks end; its open case (investigation, pending approval or pending information) is cancelled with its workflow and approval (`XXCMP_CASE_PKG.CANCEL_CASE`) and the request follows its case to Cancelled; a Pending party only this request uses is Cancelled.


## KYC 110 - request list review (I-121)
- **Columns:** Request ID, Counterparty Name, Counterparty Type, Requested By, Current Request Status, Awaiting Action From, KYC Risk Score, Age (Days), Last Updated, Last Action Comments, Case Reference, Action, Cancel; the list opens newest request first.
- **Last Action Comments:** the latest comment on the request: the workflow history (approver or Compliance comment, information requested) and, for users who see cases, the case notes and decision comments; shortened; empty for a Draft and when there is none.
- **Age (Days):** days since the last workflow action while the request is open.
- **KYC Risk Score:** the case's risk score, shown only once the case is concluded (Approved or Rejected) and only to users who see cases.
- **Status labels and colours:** Under Review is In Review (blue), Pending Information is Awaiting Information (amber), Draft gray, Approved green, Rejected red, KYC Not Required purple.
- **Create button:** Create KYC Report Request.

## KYC 110 - request documents (I-125)
- **On the request:** documents attached on the Create Request review page (203) belong to the request, not to the party. The request pages show them (203 with Add Document; 205 and 206 read only); the party's own documents are still shown on the party pages, the request view and the approval screen, and on the case.
- **Checks:** the mandatory documents check at submit, the document checklist, and the case's mandatory document verification count the request's documents and the party's.
- **When approved:** once the request is Approved (its case approved), or closed as KYC Not Required, all the request's documents are copied to the party (COMMON's attachment copy: the stored files are shared). The request keeps its own list.
- **Rejected or cancelled:** the documents stay with the request and never reach the party.

## KYC 110 - one Actions column and the information asked for (I-122)
- **Approval screen (206):** Request Information asks what the requester must provide: Documents, Clarification or an update to the information (required), together with the comment.
- **Request list:** one Actions column. Edit / Withdraw and Cancel KYC Report Request as before. While the request is Awaiting Information it shows what Compliance asked for: Additional Documents Requested (opens the documents region of the review page, with Add Document), Additional Clarification Requested (opens the response region, where the requester comments and responds) or Update to Information Request (opens the request like Edit).

## KYC 112 - fixes after the business review
- **Request documents (#325):** Add Document and the Request Documents list are on every create / edit step (201-204 once the request is saved) and on 205 / 206, for the requester while the request is Draft, Information Needed or Rejected. When Compliance asks for documents the requester adds them on the review step (203) and answers there.
- **Stages bar (#329):** not shown while the request has no workflow transaction (new or Draft); shown for every other status.
- **Header badge (#326):** a request with status KYC Not Required shows one badge, not two.
- **List columns (#330):** Report Risk Scoring, Age (Days) and Last Action Comments are in the default view of the request list.
- **Install (#322):** the status-label and information-request-type scripts (18l, 18m) run in install mode so an install from App Builder works.
- **Report Risk Scoring (#332):** the list column is named Report Risk Scoring; it is filled only for concluded reports (case Approved or Rejected) and only for users who see cases. Requested By stays.

## KYC 113 - Reject and Request Information say what the requester does next (#334)
- **Approval task (206):** Reject, Request for Information and Assign each open a dialog. Assign asks for the contributor. Request for Information and Reject also ask what the requester must provide (required): Additional Documents, Clarification or Update information. Defaults: Request for Information = Additional Documents; Reject = Update to Information Request.
- **Reject:** the request is Rejected and goes back to the requester; the chosen type is kept with the request (`INFO_REQUEST_TYPE`).
- **Requester's Actions column (200):** shows the type for Awaiting Information and for Rejected requests (no case): Additional Documents Requested opens the review step at the documents region; Additional Clarification Requested opens the respond region (Awaiting Information) or the request (Rejected, which has no respond box); Update to Information Request opens the request like Edit.

## Change - Documents inline, checklist, after Submit (KYC 116, #346, #356, #360)

- Add Document opens COMMON's Add Documents dialog over the same page: one category, one or several files; the page does not change and the document list refreshes.
- The requester sees the Document Checklist (mandatory documents, Present or Missing) on the create and edit steps.
- After Submit and after Respond the user goes to the KYC Requests list with a message.

## Change - Frozen business review items (KYC 118)

- **Status labels (#354):** Submitted is shown as Under Document Review and Under Review as Under Report Production, everywhere (the codes do not change).
- **KYC Requests list (#353, #361):** Age (Days) is the days since the request was created (open requests); the former Age is Action Pending For (Days). The New Requests box with its checkboxes and Assign button is removed.
- **Questions (#355):** each answer of a choice question is a drop down under its question text.
- **Requesting department (#348):** it is the user's own department and cannot be changed, unless the user has access to several departments or is in Risk Management / Compliance.
- **Documents (#362, #346, #356):** requesters see one Documents section (the request's documents); Party Documents is shown only to Compliance. On the create / edit steps the requester removes a document while the request can still be edited. The Document Checklist is visible to the requester.
- **Dates (#357):** date fields use the date picker with month and year pickers; past dates from 01-01-1900 to today (an expiry date has no upper limit).
- **Autosave:** Next, Previous and Save as Draft on the question and party steps already save the answers; Add Document opens a dialog over the page, so nothing is lost.

## Change - Add Document dialog (KYC 119, #346)

- Add Document asks the server for the dialog URL (only while the request can be edited and adding is allowed) and opens COMMON's Add Documents dialog over the page; a message appears when it cannot be opened.

## Change - Documents on the last step only (KYC 120)

- On Create Request, Add Document, the Documents list (with Remove) and the Document Checklist are on step 3 (Review and Submit) only, not on the Counterparty and Questions steps. The request pages keep Documents.

## Change - Submit message (KYC 121, #409)

- After Submit the user lands on the KYC Requests list with the message "The KYC request for [name of the individual or company] has been submitted for the Risk Management Division review". A request closed as KYC Not Required keeps "KYC is not needed. Kindly proceed."

## Change - Replace a document (KYC 121, #410)

- On the documents of a request (Create Request step 3, and where the request can still be edited, e.g. when information is asked for) each file has Replace and Remove. Replace opens COMMON's Document dialog over the page: the requester chooses the new file (and, if needed, the issue and expiry dates); the earlier versions are kept and the list refreshes when the dialog closes. Allowed only while the request can be edited and as the page registration permits an update (COMMON 147, #412).


## Change - Documents of a request sent back for information (KYC 123, #435)
- The requester can add, replace and remove the documents of the request on the request pages while the request is a Draft, Awaiting Information or Rejected - also once a case exists. Other users and other statuses see the documents without these actions.

## Change - The request wizard: Documents step, resume, wording (KYC 123, #433)
- The request wizard has **four steps**: Counterparty, **KYC Request Risk Scoring** (the screening questions; was "Questions"), **Documents**, Review and Submit.
- **Documents (step 3)** is a step of its own: the list of the mandatory documents (the Mandatory Document Rules of the counterparty) with whether each is attached, Add Document, and Replace / Remove. **Next** is refused until at least one document is attached and every mandatory document is in. Review and Submit lists the documents (to check) and submits; Submit is refused without a document.
- **Edit resumes where the requester left**: the wizard remembers the step the requester was last on (the column `LAST_STEP`), and Edit on the KYC Requests list opens the request there (not on the first step). The action for "documents requested" opens the Documents step.
- The first screening question reads **"Country Where Contract will be Provided"** (was "Country of Origin"); the action for requested documents reads **"Add / Update Documents"** (was "Additional Documents Requested").
- Not changed: Save as Draft returns to the KYC Requests list.
