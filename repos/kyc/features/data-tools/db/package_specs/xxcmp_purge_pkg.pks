--------------------------------------------------------------------------------
-- XXCMP_PURGE_PKG (KYC, schema XXCUS): deletes KYC's transaction data in a test environment (release 114, #327).
--   KYC's own rows - requests and their answers, parties with contacts / relationships / checks, cases with notes,
--   decisions, funds, FIU reports, UBO determinations, screenings, verifications, risk scores and RFIs, monitoring
--   alerts - then COMMON's XXFND_PURGE_PKG for the KYC rows held by COMMON (RFIs, approvals, documents, communications,
--   notifications, audit rows, open workflows and tasks). Setup data and users stay. One transaction: a dry run rolls back.
--   Guards (in COMMON): only the database user ADMIN, P_CONFIRM = 'DELETE ALL KYC DATA', and the setting Allow data
--   purge enabled. P_DRY_RUN defaults to 'Y'.
--------------------------------------------------------------------------------
create or replace package xxcmp_purge_pkg authid definer as
    procedure purge_data(p_confirm in varchar2, p_dry_run in varchar2 default 'Y');
end xxcmp_purge_pkg;
/
/
