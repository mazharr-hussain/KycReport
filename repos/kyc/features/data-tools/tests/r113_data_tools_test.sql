-- KYC 113: the guards of the data tools. Run as XXCUS (not ADMIN): the purge and the sample data are refused, nothing is
-- deleted or created.
set serveroutput on size unlimited feedback off
declare
    l_n pls_integer;
    procedure ok(p_label varchar2, p_cond boolean) is
    begin
        dbms_output.put_line(case when p_cond then 'PASS ' else 'FAIL ' end || p_label);
    end;
begin
    begin
        xxcmp_purge_pkg.purge_data('DELETE ALL KYC DATA', 'Y');
        ok('the purge refuses a session that is not ADMIN', false);
    exception
        when others then ok('the purge refuses a session that is not ADMIN (' || sqlcode || ')', sqlcode = -20910);
    end;
    begin
        xxcmp_test_data_pkg.create_sample_data('CREATE SAMPLE KYC DATA');
        ok('the sample data refuses a session that is not ADMIN', false);
    exception
        when others then ok('the sample data refuses a session that is not ADMIN (' || sqlcode || ')', sqlcode = -20730);
    end;
    -- KYC 114 (#341): the tools are registered with COMMON's Data Tools page
    select count(*) into l_n from xxfnd_data_tools
     where application_code = 'KYC' and tool_code in ('PURGE', 'SAMPLE_DATA') and enabled_flag = 'Y';
    ok('KYC registered its two data tools with COMMON', l_n = 2);
    select count(*) into l_n from xxfnd_data_tools
     where application_code = 'KYC' and tool_code = 'PURGE' and confirm_text = 'DELETE ALL KYC DATA'
       and setting_code = 'ALLOW_DATA_PURGE' and dry_run_supported = 'Y';
    ok('the purge tool: confirmation text, setting and dry run', l_n = 1);
end;
/
