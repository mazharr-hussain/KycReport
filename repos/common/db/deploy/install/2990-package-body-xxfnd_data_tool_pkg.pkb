--------------------------------------------------------------------------------
-- XXFND_DATA_TOOL_PKG body (release 139, #333). See the specification.
--------------------------------------------------------------------------------
create or replace package body xxfnd_data_tool_pkg as

    g_authorised boolean := false;

    function authorised_run_yn return varchar2 is
    begin
        return case when g_authorised then 'Y' else 'N' end;
    end authorised_run_yn;

    function setting_enabled_yn(p_setting_code in varchar2) return varchar2 is
        l_n pls_integer;
    begin
        select count(*) into l_n
          from xxfnd_lookup_values
         where lookup_type = 'XXFND_DATA_TOOLS' and lookup_code = upper(p_setting_code) and enabled_flag = 'Y'
           and trunc(sysdate) between start_date_active and nvl(end_date_active, trunc(sysdate));
        return case when l_n > 0 then 'Y' else 'N' end;
    end setting_enabled_yn;

    procedure register_tool(p_application_code   in varchar2,
                            p_tool_code          in varchar2,
                            p_tool_name          in varchar2,
                            p_call_block         in varchar2,
                            p_confirm_text       in varchar2,
                            p_description        in varchar2 default null,
                            p_setting_code       in varchar2 default null,
                            p_dry_run_supported  in varchar2 default 'N',
                            p_options_label      in varchar2 default null,
                            p_display_sequence   in number   default 10) is
        l_app varchar2(30) := xxfnd_application_pkg.registered_code(p_application_code);   -- refuses an application that is not registered
    begin
        merge into xxfnd_data_tools t
        using (select l_app application_code, upper(p_tool_code) tool_code from dual) s
           on (t.application_code = s.application_code and t.tool_code = s.tool_code)
         when matched then update
              set tool_name = p_tool_name, description = p_description, call_block = p_call_block,
                  confirm_text = p_confirm_text, setting_code = upper(p_setting_code),
                  dry_run_supported = nvl(upper(p_dry_run_supported), 'N'), options_label = p_options_label,
                  display_sequence = nvl(p_display_sequence, 10)
         when not matched then insert (application_code, tool_code, tool_name, description, call_block, confirm_text,
                                       setting_code, dry_run_supported, options_label, display_sequence)
              values (s.application_code, s.tool_code, p_tool_name, p_description, p_call_block, p_confirm_text,
                      upper(p_setting_code), nvl(upper(p_dry_run_supported), 'N'), p_options_label, nvl(p_display_sequence, 10));
    end register_tool;

    function queue_run(p_application_code in varchar2,
                       p_tool_code        in varchar2,
                       p_dry_run          in varchar2 default 'Y',
                       p_options          in varchar2 default null,
                       p_confirm          in varchar2 default null) return number is
        l_tool xxfnd_data_tools%rowtype;
        l_dry  varchar2(1);
        l_n    pls_integer;
        l_id   number;
    begin
        if not xxfnd_privilege_pkg.has_privilege('DATA_TOOLS', 'MANAGE') then
            xxfnd_error_pkg.raise_error('XXFND_DATA_TOOL_NOT_ALLOWED');
        end if;
        begin
            select * into l_tool from xxfnd_data_tools
             where application_code = upper(p_application_code) and tool_code = upper(p_tool_code) and enabled_flag = 'Y';
        exception
            when no_data_found then
                xxfnd_error_pkg.raise_error('XXFND_DATA_TOOL_UNKNOWN', apex_t_varchar2(upper(p_application_code) || ' ' || upper(p_tool_code)));
        end;
        if p_confirm is null or p_confirm <> l_tool.confirm_text then
            xxfnd_error_pkg.raise_error('XXFND_DATA_TOOL_CONFIRM', apex_t_varchar2(l_tool.confirm_text));
        end if;
        if l_tool.setting_code is not null and setting_enabled_yn(l_tool.setting_code) = 'N' then
            xxfnd_error_pkg.raise_error('XXFND_DATA_TOOL_SETTING_OFF', apex_t_varchar2(l_tool.setting_code));
        end if;
        if p_options is not null and not regexp_like(p_options, '^[A-Za-z0-9_, ]{1,500}$') then
            xxfnd_error_pkg.raise_error('XXFND_DATA_TOOL_OPTIONS');
        end if;
        select count(*) into l_n from xxfnd_data_tool_runs
         where application_code = l_tool.application_code and status in ('QUEUED', 'RUNNING');
        if l_n > 0 then
            xxfnd_error_pkg.raise_error('XXFND_DATA_TOOL_BUSY', apex_t_varchar2(l_tool.application_code));
        end if;
        l_dry := case when l_tool.dry_run_supported = 'Y' and upper(nvl(p_dry_run, 'Y')) <> 'N' then 'Y' else 'N' end;
        insert into xxfnd_data_tool_runs (tool_id, application_code, tool_code, tool_name, dry_run, options, status, requested_by)
        values (l_tool.tool_id, l_tool.application_code, l_tool.tool_code, l_tool.tool_name, l_dry, p_options, 'QUEUED',
                xxfnd_util_pkg.current_user)
        returning run_id into l_id;
        commit;   -- the job reads the run
        dbms_scheduler.create_job(job_name   => 'XXFND_DATA_TOOL_' || l_id,
                                  job_type   => 'PLSQL_BLOCK',
                                  job_action => 'begin xxfnd_data_tool_pkg.execute_run(' || l_id || '); end;',
                                  start_date => systimestamp,
                                  enabled    => true,
                                  auto_drop  => true);
        return l_id;
    end queue_run;

    procedure execute_run(p_run_id in number) is
        l_run    xxfnd_data_tool_runs%rowtype;
        l_tool   xxfnd_data_tools%rowtype;
        l_sql    varchar2(4000);
        l_out    clob;
        l_line   varchar2(32767);
        l_status integer;
        l_err    varchar2(4000);

        -- what the tool printed (DBMS_OUTPUT), kept with the run
        procedure collect is
        begin
            loop
                dbms_output.get_line(l_line, l_status);
                exit when l_status <> 0;
                l_out := l_out || l_line || chr(10);
            end loop;
        end collect;
    begin
        -- the job runs as the schema of COMMON; only a queued run can start
        if sys_context('USERENV', 'SESSION_USER') <> sys_context('USERENV', 'CURRENT_USER') then
            xxfnd_error_pkg.raise_error('XXFND_DATA_TOOL_NOT_ALLOWED');
        end if;
        select * into l_run from xxfnd_data_tool_runs where run_id = p_run_id;
        if l_run.status <> 'QUEUED' then
            xxfnd_error_pkg.raise_error('XXFND_DATA_TOOL_NOT_QUEUED', apex_t_varchar2(to_char(p_run_id)));
        end if;
        select * into l_tool from xxfnd_data_tools where tool_id = l_run.tool_id;
        update xxfnd_data_tool_runs set status = 'RUNNING', started_date = systimestamp where run_id = p_run_id;
        commit;
        dbms_lob.createtemporary(l_out, true);
        dbms_output.enable(null);
        -- the checked values go into the registered block (the confirm text is the registered one; the options passed
        -- the pattern check in QUEUE_RUN)
        l_sql := replace(replace(replace(l_tool.call_block,
                     ':confirm', dbms_assert.enquote_literal(l_tool.confirm_text)),
                     ':dry_run', dbms_assert.enquote_literal(l_run.dry_run)),
                     ':options', dbms_assert.enquote_literal(nvl(l_run.options, ' ')));
        g_authorised := true;
        begin
            execute immediate l_sql;
            collect;
            g_authorised := false;
            update xxfnd_data_tool_runs
               set status = 'SUCCEEDED', finished_date = systimestamp, output = l_out
             where run_id = p_run_id;
        exception
            when others then
                g_authorised := false;
                l_err := substr(sqlerrm || ' ' || dbms_utility.format_error_backtrace, 1, 4000);
                rollback;
                collect;
                update xxfnd_data_tool_runs
                   set status = 'FAILED', finished_date = systimestamp, output = l_out, error_message = l_err
                 where run_id = p_run_id;
        end;
        commit;
    end execute_run;

end xxfnd_data_tool_pkg;
/
