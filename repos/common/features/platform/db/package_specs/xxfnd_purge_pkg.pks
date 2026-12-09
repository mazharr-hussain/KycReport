--------------------------------------------------------------------------------
-- XXFND_PURGE_PKG (COMMON, schema XXFUSION): removes one application's transaction data held by COMMON.
--   Deletes ONE application's transaction rows held by COMMON, and nothing else: its information requests (RFIs) with
--   their rounds, communications, notifications, approval transactions and steps, the documents attached to the records
--   it names (links, stored files, documents with versions), the audit rows of the tables it names, and it ends the
--   application's open APEX workflows and tasks. Never touches setup data, users, or another application's rows.
--   Safe by default: P_DRY_RUN = 'Y' tries everything, prints the rows per step (DBMS_OUTPUT) and rolls back.
--   Guards: only the database user ADMIN may call it, and P_CONFIRM must be 'DELETE ALL <APPLICATION CODE> DATA'.
--   Called by the application's own purge package (KYC: XXCMP_PURGE_PKG); it can also be called directly.
--------------------------------------------------------------------------------
create or replace package xxfnd_purge_pkg authid definer as
    -- Stops the call unless the session user is ADMIN and P_CONFIRM is exactly 'DELETE ALL <CODE> DATA'.
    procedure check_allowed(p_application_code in varchar2, p_confirm in varchar2);

    -- P_DOCUMENT_ENTITIES: the document entities of the application's records (their attachments go).
    -- P_AUDIT_TABLES: the application tables whose audit rows go. P_APEX_APPLICATION_ID / P_WORKSPACE: where its open
    -- workflows and tasks are ended (only with P_DRY_RUN = 'N').
    procedure purge_application(p_application_code    in varchar2,
                                p_confirm              in varchar2,
                                p_dry_run              in varchar2 default 'Y',
                                p_document_entities    in apex_t_varchar2 default apex_t_varchar2(),
                                p_audit_tables         in apex_t_varchar2 default apex_t_varchar2(),
                                p_apex_application_id  in number default null,
                                p_workspace            in varchar2 default null);
end xxfnd_purge_pkg;
/
