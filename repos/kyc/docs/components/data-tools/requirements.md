# Data Tools - requirements (KYC)

Functional requirements of the component. Source of truth: this file (changed in the same PR as the code).

## Data Tools

- **Purpose:** reset a KYC test environment and fill it with sample data.
- **Purge (#327):** deletes KYC's requests, parties, cases and their data, then calls COMMON's purge for the KYC rows COMMON holds (RFIs, approvals, documents, communications, notifications, audit rows, open workflows and tasks). Setup data and users stay. Dry run by default; only ADMIN, the confirm text `DELETE ALL KYC DATA`, and the COMMON setting Allow data purge enabled.
- **Sample data (#328):** creates counterparties, requests, cases and their workflow transactions in these states: Draft, KYC Not Required (score 3 and 7), Submitted, Under Review, Awaiting Information (documents, clarification, update), case information request, In Approval, Approved, Rejected, Cancelled. Users are picked by role (TEST users first) or given by name. Only ADMIN, with the confirm text `CREATE SAMPLE KYC DATA`.
- **Why:** test environments need a repeatable clean start and realistic data in every status.
- **How it's built:** *Custom:* `XXCMP_PURGE_PKG`, `XXCMP_TEST_DATA_PKG`; no screen, no table. Later run from COMMON's Data Tools page (#333).
