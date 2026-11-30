--------------------------------------------------------------------------------
-- XXCMP_PURGE_PKG body (see the specification).
--------------------------------------------------------------------------------
create or replace package body xxcmp_purge_pkg as

    g_total pls_integer := 0;

    procedure say(p_label in varchar2, p_rows in number) is
    begin
        dbms_output.put_line(rpad(p_label, 46) || p_rows);
        g_total := g_total + p_rows;
    end say;

    procedure purge_data(p_confirm in varchar2, p_dry_run in varchar2 default 'Y') is
        l_dry  varchar2(1) := case when upper(nvl(p_dry_run, 'Y')) = 'N' then 'N' else 'Y' end;
        l_app  number;
    begin
        xxfnd_purge_pkg.check_allowed('KYC', p_confirm);     -- ADMIN only, exact confirmation text
        g_total := 0;
        dbms_output.put_line('KYC data - ' || case when l_dry = 'N' then 'DELETE FOR REAL' else 'DRY RUN (rolled back)' end);

        delete from xxcmp_request_answers;          say('request answers', sql%rowcount);
        delete from xxcmp_doc_verifications;        say('case document verifications', sql%rowcount);
        delete from xxcmp_case_decisions;           say('case decisions', sql%rowcount);
        delete from xxcmp_case_notes;               say('case notes', sql%rowcount);
        delete from xxcmp_case_funds;               say('case funds', sql%rowcount);
        delete from xxcmp_fiu_reports;              say('FIU reports', sql%rowcount);
        -- retired table (release 92): its rows stay until now; dynamic, so that no package depends on it (kyc92_retire_test)
        execute immediate 'delete from xxcmp_ubo_determinations';   say('UBO determinations (retired table)', sql%rowcount);
        delete from xxcmp_screenings;               say('screenings', sql%rowcount);
        delete from xxcmp_case_risk_scores;         say('case risk scores', sql%rowcount);
        delete from xxcmp_rfis;                     say('case RFIs (KYC history)', sql%rowcount);
        delete from xxcmp_alerts;                   say('monitoring alerts', sql%rowcount);
        delete from xxcmp_cases;                    say('cases', sql%rowcount);
        delete from xxcmp_requests;                 say('requests', sql%rowcount);
        delete from xxcmp_party_id_verifications;   say('party ID verifications', sql%rowcount);
        delete from xxcmp_party_registry_checks;    say('party registry checks', sql%rowcount);
        delete from xxcmp_party_relationships;      say('party relationships', sql%rowcount);
        delete from xxcmp_party_contacts;           say('party contacts', sql%rowcount);
        delete from xxcmp_parties;                  say('parties', sql%rowcount);
        dbms_output.put_line(rpad('KYC TABLES total rows', 46) || g_total);

        select max(application_id) into l_app from apex_applications where workspace = 'XXCUS' and upper(alias) = 'KYC';
        -- COMMON's side, in the same transaction: a dry run rolls back both
        xxfnd_purge_pkg.purge_application(
            p_application_code   => 'KYC',
            p_confirm            => p_confirm,
            p_dry_run            => l_dry,
            p_document_entities  => apex_t_varchar2('XXCMP_PARTIES', 'XXCMP_REQUESTS', 'XXCMP_CASES', 'XXCMP_RFIS',
                                                    'XXCMP_PARTY_ID_VERIFICATIONS', 'XXCMP_PARTY_REGISTRY_CHECKS'),
            p_audit_tables       => apex_t_varchar2('XXCMP_REQUESTS', 'XXCMP_REQUEST_ANSWERS', 'XXCMP_PARTIES',
                                                    'XXCMP_PARTY_CONTACTS', 'XXCMP_PARTY_RELATIONSHIPS',
                                                    'XXCMP_PARTY_ID_VERIFICATIONS', 'XXCMP_PARTY_REGISTRY_CHECKS',
                                                    'XXCMP_CASES', 'XXCMP_CASE_NOTES', 'XXCMP_CASE_DECISIONS',
                                                    'XXCMP_SCREENINGS', 'XXCMP_DOC_VERIFICATIONS', 'XXCMP_CASE_FUNDS',
                                                    'XXCMP_FIU_REPORTS', 'XXCMP_UBO_DETERMINATIONS', 'XXCMP_ALERTS',
                                                    'XXCMP_CASE_RISK_SCORES', 'XXCMP_RFIS'),
            p_apex_application_id => l_app,
            p_workspace           => 'XXCUS');
    exception
        when others then
            rollback;
            raise;
    end purge_data;

end xxcmp_purge_pkg;
/
