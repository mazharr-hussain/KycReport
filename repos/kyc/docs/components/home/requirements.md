# Home - requirements (KYC)

Functional requirements of the component. Source of truth: this file (changed in the same PR as the code); the
application summary is `repos/kyc/docs/README.md`. Open KYC items are on the "KYC Application" board.

## Home

- **Purpose:** The KYC landing page.
- **What it does:** Page 1: KPI tiles (department requests, my tasks, information requested from me), Create Request; page 10010 About.
- **Why:** Each user starts from what needs their action.

## KYC 105 - home KPIs
- **Requester:** Department and My rows - Total, Pending Information, Open (Draft, Submitted, Under Review, In Approval, Information Needed), Closed (Approved, Rejected, Cancelled, KYC Not Required); each opens the request list filtered.
- **L1:** the New Requests tile is removed (KYC 118): a request is assigned on its approval task screen; Requests Awaiting My Approval covers it.

## KYC 110 - business review labels (I-120)
- **Tiles:** Total Department Requests, Department Requests Awaiting Information, Open Department Requests, Closed Department Requests, My Requests (Total), My Requests Awaiting Information, My Open Requests, My Closed Requests, Requests Awaiting My Approval; Information requested from me is unchanged.
- **Button and region:** Create KYC Report Request; the My Tasks region is My Pending Tasks. Columns: KYC Process Reference, Action, Description (last comment on the request), Due, Waiting since.

## Change - Tiles and menu (KYC 118)

- The tiles that wait for the user's action turn red above 0: My Requests Awaiting Information, Requests Awaiting My Approval, Information requested from me (#347).
- My Tasks is removed from the side menu; Home shows My Pending Tasks (#352).

## Change - Help (KYC 123, #450)
- KYC's navigation bar has a **Help** entry (COMMON's Help page): the guide, manual and video of the page the user is on, then those of the whole application.
- The first material is one guide per KYC page, taken from the page's own help text and added through COMMON's `XXFND_HELP_PKG.REGISTER_MATERIAL`. Manuals and videos, and any change to a guide, are added on COMMON's Help Material screen - no KYC release is needed.
