# Kyc Rules - requirements (KYC)

Functional requirements of the component. Source of truth: this file (changed in the same PR as the code); the
application summary is `repos/kyc/docs/README.md`. Open KYC items are on the "KYC Application" board.

## Kyc Rules

- **Purpose:** The rules behind KYC decisions.
- **What it does:** 138 / 139 mandatory document rules; 160-162 questionnaires and questions (risk points, critical and waiver answers); 163 / 164 conclusion templates; 165 approval matrix; 167 risk model.
- **Why:** KYC policy changes are made by administrators as data, with maker-checker approval.

## KYC 111 - the five intake questions (I-123, I-007)
- **Questions:** the screening questions of the request screen are replaced by five business questions, each answer with its points: Country of Origin; Third Party Type / Geographic Origin and Ownership Structure; Third Party Business Relationship Type; Contractual Financial Exposure; Related Party Relationship Disclosure. Both requester questionnaires (Corporate and Individual) ask the same five. Administrators add, edit, retire and re-score them on pages 160-162 (maker-checker, audit log, as before).
- **KYC required or not:** the total score decides - 8 or more = KYC required (the request goes to Compliance), 7 or less = KYC not required (the questionnaire's low risk max score is 7). There are no gate questions.
- **Risk tiers on the case:** Low from 0, Medium from 9, High from 17 (page 167; 12-month reviews). The earlier questions are switched off; the officer investigation questions are unchanged.

## KYC 122 - Master-data forms: Save as Draft and Submit (I-414)
- **Mandatory Document Rule (139):** the buttons follow the rule's status, from COMMON (`XXFND_APPROVAL_PKG.ACTION_ALLOWED`): new or draft = Save as Draft + Submit; rejected = Save as Draft + Resubmit; pending approval = none; approved = Save. Delete only for a draft or rejected rule.
- **Question (162):** Save as Draft saves the question and its answers; Submit sends the answers of the question together (they are approved as one unit).
- **Submit:** if approval is on for the table (and the KYC approval workflow is on) it becomes pending approval and a task; otherwise it is approved at once (COMMON `SUBMIT_CHANGE`). The maker-checker triggers pass the table name so the switch applies.
