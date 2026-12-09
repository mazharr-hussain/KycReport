# Parties - requirements (KYC)

Functional requirements of the component. Source of truth: this file (changed in the same PR as the code); the
application summary is `repos/kyc/docs/README.md`. Open KYC items are on the "KYC Application" board.

## Parties

- **Purpose:** The counterparty master (organisations and individuals).
- **What it does:** 20 lists parties; 21 shows a party; 22 contacts; 23 owners and officers; 24 / 25 party details; 26 ID verification; 27 registry check.
- **Why:** One record per counterparty, shared by requests, cases and monitoring.

## Change - Date fields (KYC 118, #357)

- The date fields of the counterparty and its checks (date of birth / incorporation, relationship start, ID issue and verified dates, registry incorporation and checked dates) use the date picker with the month and year pickers; past dates from 01-01-1900 to today. Expiry and end dates have no upper limit.
