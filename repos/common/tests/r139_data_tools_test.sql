-- COMMON 139 (#333): the data tools. Run as XXFUSION (no APEX session). A harmless test tool is registered, a queued run is
-- executed directly, and everything is deleted again. The job (DBMS_SCHEDULER) is not started here.
set serveroutput on size unlimited feedback off
declare
    l_tool   number;
    l_run    number;
    l_status varchar2(20);
    l_out    clob;
    l_err    varchar2(4000);
    procedure ok(p_label varchar2, p_cond boolean) is
    begin
        dbms_output.put_line(case when p_cond then 'PASS ' else 'FAIL ' end || p_label);
    end;
    function new_run(p_code varchar2, p_options varchar2) return number is
        l number;
    begin
        select tool_id into l from xxfnd_data_tools where application_code = 'COMMON' and tool_code = p_code;
        insert into xxfnd_data_tool_runs (tool_id, application_code, tool_code, tool_name, dry_run, options, status, requested_by)
        values (l, 'COMMON', p_code, 'Test tool', 'Y', p_options, 'QUEUED', 'TEST') returning run_id into l;
        commit;   -- the run's bookkeeping is autonomous (release 142): it sees only committed rows
        return l;
    end new_run;
begin
    xxfnd_data_tool_pkg.register_tool('COMMON', 'TEST_139', 'Test tool',
        'begin xxfnd_util_pkg.log(''hello '' || :options || '' '' || :dry_run || '' '' || xxfnd_data_tool_pkg.authorised_run_yn); end;',
        'TEST 139', 'A test tool', null, 'Y', 'Options');
    xxfnd_data_tool_pkg.register_tool('COMMON', 'TEST_139_FAIL', 'Failing test tool',
        'begin raise_application_error(-20999, ''boom''); end;', 'TEST 139 FAIL', null, null, 'N', null);
    ok('a tool is registered', xxfnd_data_tool_pkg.setting_enabled_yn('NO_SUCH_SETTING') = 'N');
    select count(*) into l_tool from xxfnd_data_tools where application_code = 'COMMON' and tool_code in ('TEST_139', 'TEST_139_FAIL');
    ok('both test tools are registered', l_tool = 2);

    ok('outside a run nothing is authorised', xxfnd_data_tool_pkg.authorised_run_yn = 'N');
    begin
        l_run := xxfnd_data_tool_pkg.queue_run('COMMON', 'TEST_139', 'Y', 'A', 'TEST 139');
        ok('a session without the privilege may not queue a run', false);
    exception
        when others then ok('a session without the privilege may not queue a run (' || sqlcode || ')', sqlcode = -20913);
    end;

    l_run := new_run('TEST_139', 'A, B');
    xxfnd_data_tool_pkg.execute_run(l_run);
    select status, output into l_status, l_out from xxfnd_data_tool_runs where run_id = l_run;
    ok('a queued run is executed: ' || l_status, l_status = 'SUCCEEDED');
    ok('its output is kept and the run was authorised: ' || trim(l_out), instr(l_out, 'hello A, B Y Y') > 0   -- the options, the dry run flag and the authorisation flag, as the tool wrote them to the run log);
    ok('the authorisation ends with the run', xxfnd_data_tool_pkg.authorised_run_yn = 'N');
    begin
        xxfnd_data_tool_pkg.execute_run(l_run);
        ok('a run that is not queued is refused', false);
    exception
        when others then ok('a run that is not queued is refused (' || sqlcode || ')', sqlcode = -20919);
    end;

    l_run := new_run('TEST_139_FAIL', null);
    xxfnd_data_tool_pkg.execute_run(l_run);
    select status, error_message into l_status, l_err from xxfnd_data_tool_runs where run_id = l_run;
    ok('a failing tool is reported: ' || l_status, l_status = 'FAILED' and l_err like '%boom%');

    -- release 142: the run log
    xxfnd_util_pkg.log_clear;
    xxfnd_util_pkg.log('one');
    xxfnd_util_pkg.log('two');
    ok('the log keeps what was written', dbms_lob.instr(xxfnd_util_pkg.log_text, 'one' || chr(10) || 'two') = 1);
    xxfnd_util_pkg.log_clear;
    ok('the log is cleared', nvl(dbms_lob.getlength(xxfnd_util_pkg.log_text), 0) = 0);

    delete from xxfnd_data_tools where application_code = 'COMMON' and tool_code in ('TEST_139', 'TEST_139_FAIL');
    commit;
exception
    when others then
        delete from xxfnd_data_tools where application_code = 'COMMON' and tool_code in ('TEST_139', 'TEST_139_FAIL');
        commit;
        raise;
end;
/
