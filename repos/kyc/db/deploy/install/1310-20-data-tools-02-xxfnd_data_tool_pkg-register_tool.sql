--------------------------------------------------------------------------------
-- 20 Data tools, part 2 (release 114, #341). KYC only (XXCUS); install and every upgrade, after COMMON 139.
--   KYC registers its two data tools with COMMON's Data Tools page (page 178) through COMMON's routine
--   XXFND_DATA_TOOL_PKG.REGISTER_TOOL, and grants COMMON's schema EXECUTE on the two packages (the page runs a tool in a
--   job as COMMON's schema). A re-run updates the registration; nothing else changes.
--------------------------------------------------------------------------------
declare
    l_me     varchar2(128) := sys_context('USERENV', 'CURRENT_SCHEMA');
    l_common varchar2(128);
begin
    select max(owner) into l_common from all_objects where object_name = 'XXFND_DATA_TOOL_PKG' and object_type = 'PACKAGE';
    if l_common is not null then
        execute immediate 'grant execute on ' || dbms_assert.enquote_name(l_me, false) || '.XXCMP_PURGE_PKG to '
                          || dbms_assert.enquote_name(l_common, false);
        execute immediate 'grant execute on ' || dbms_assert.enquote_name(l_me, false) || '.XXCMP_TEST_DATA_PKG to '
                          || dbms_assert.enquote_name(l_common, false);
    end if;
    xxfnd_data_tool_pkg.register_tool(
        p_application_code  => 'KYC',
        p_tool_code         => 'PURGE',
        p_tool_name         => 'Delete KYC data',
        p_description       => 'Deletes the KYC requests, parties, cases and their workflow transactions, documents and audit rows. Setup data and users stay. Try a dry run first.',
        p_call_block        => 'begin ' || l_me || '.xxcmp_purge_pkg.purge_data(p_confirm => :confirm, p_dry_run => :dry_run); end;',
        p_confirm_text      => 'DELETE ALL KYC DATA',
        p_setting_code      => 'ALLOW_DATA_PURGE',
        p_dry_run_supported => 'Y',
        p_display_sequence  => 10);
    xxfnd_data_tool_pkg.register_tool(
        p_application_code  => 'KYC',
        p_tool_code         => 'SAMPLE_DATA',
        p_tool_name         => 'Create KYC sample data',
        p_description       => 'Creates sample requests, parties, cases and workflow transactions in many statuses, with the users picked by role. Options: the scenarios (empty = ALL), for example DRAFT,NOT_REQUIRED or UNDER_REVIEW,APPROVED. It takes several minutes; run it in parts.',
        p_call_block        => 'begin ' || l_me || '.xxcmp_test_data_pkg.create_sample_data(p_confirm => :confirm, p_scenarios => nvl(trim(:options), ''ALL'')); end;',
        p_confirm_text      => 'CREATE SAMPLE KYC DATA',
        p_setting_code      => 'ALLOW_SAMPLE_DATA',
        p_dry_run_supported => 'N',
        p_options_label     => 'Scenarios',
        p_display_sequence  => 20);
    commit;
end;
/
