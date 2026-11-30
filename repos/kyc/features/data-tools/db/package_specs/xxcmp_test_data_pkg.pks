--------------------------------------------------------------------------------
-- XXCMP_TEST_DATA_PKG (KYC, schema XXCUS): sample KYC data for test environments (release 114, #328).
--   CREATE_SAMPLE_DATA makes sample counterparties, requests, cases and their workflow transactions in many statuses
--   through KYC's own routines and the real workflows, in APEX sessions of users picked by role (names starting with TEST
--   first) or given by name. Only the database user ADMIN, with P_CONFIRM = 'CREATE SAMPLE KYC DATA'. It commits what it
--   makes. Each scenario is independent: one that fails is reported and the others carry on. The workflows run in a
--   background job after each commit, so run it in parts (P_SCENARIOS): DRAFT, NOT_REQUIRED, EXEMPT_LINE, SUBMITTED,
--   UNDER_REVIEW, INFO_DOCUMENTS, INFO_CLARIFICATION, INFO_UPDATE, CASE_RFI, IN_APPROVAL, APPROVED, REJECTED, CANCELLED.
--------------------------------------------------------------------------------
create or replace package xxcmp_test_data_pkg authid definer as
    procedure create_sample_data(p_confirm in varchar2, p_scenarios in varchar2 default 'ALL',
                                 p_requester in varchar2 default null, p_requester2 in varchar2 default null,
                                 p_officer in varchar2 default null, p_manager in varchar2 default null,
                                 p_head in varchar2 default null);
end xxcmp_test_data_pkg;
/
/
