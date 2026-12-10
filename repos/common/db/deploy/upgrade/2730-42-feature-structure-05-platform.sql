--------------------------------------------------------------------------------
-- 42 COMMON 145 (#400): one privilege set for Platform. COMMON only (XXFUSION).
--   The feature PLATFORM_ACTIVITY (page 170; VIEW, MANAGE; administrators) stays as the one set and is shown as "Platform".
--   The features DATA_MODEL (175 - 177), DATA_TOOLS (178), AUDIT_LOG (111) and RETENTION (112) are retired: their pages (with
--   their tabs), setup types and menu entries move to it and the roles that held them keep the same level (VIEW -> VIEW,
--   MANAGE -> MANAGE; a role that held only CREATE gets VIEW). Page 113 (Retention Policy) is gone: it was not reachable
--   since release 81 (the policy page shows a message only). Steps 21, 27, 33 and 41g register the old codes again on every
--   run; this step takes them away again (a re-run changes nothing). An application whose administrators
--   maintained a retired function's setup (XXFND_APPLICATION_FUNCTIONS.MANAGED_IN_APP_FLAG = Y) keeps that for the set.
--------------------------------------------------------------------------------
declare
    c_into constant varchar2(30) := 'PLATFORM_ACTIVITY';
    l_n pls_integer;
begin
    xxfnd_util_pkg.set_install_mode(true);
    -- page 113 is gone
    select count(*) into l_n from xxfnd_feature_pages where app_alias = 'COMMON' and page_id = 113;
    if l_n > 0 then
        xxfnd_privilege_pkg.unregister_feature_page('COMMON', 113);
    end if;
    update xxfnd_setup_types set form_page_id = null where form_page_id = 113;
    for f in (select column_value code from table(apex_t_varchar2('DATA_MODEL', 'DATA_TOOLS', 'AUDIT_LOG', 'RETENTION'))) loop
        select count(*) into l_n from xxfnd_features where feature_code = f.code;
        if l_n > 0 then
            -- who held it keeps the same level
            merge into xxfnd_role_privileges t
            using (select distinct rp.role_code, case when p.action_code = 'MANAGE' then 'MANAGE' else 'VIEW' end action_code
                     from xxfnd_role_privileges rp
                     join xxfnd_privileges p on p.privilege_code = rp.privilege_code
                    where p.feature_code = f.code) s
               on (t.role_code = s.role_code and t.privilege_code = c_into || '.' || s.action_code)
             when not matched then insert (role_code, privilege_code) values (s.role_code, c_into || '.' || s.action_code);
            -- its pages, with their tabs
            for p in (select page_id, tab_label, tab_sequence from xxfnd_feature_pages
                       where app_alias = 'COMMON' and feature_code = f.code) loop
                xxfnd_privilege_pkg.unregister_feature_page('COMMON', p.page_id);
                xxfnd_privilege_pkg.register_feature_page('COMMON', c_into, p.page_id, p.tab_label, p.tab_sequence);
            end loop;
            -- an application whose administrators maintain the retired function's setup keeps that for the set
            merge into xxfnd_application_functions t
            using (select application_code, max(managed_in_app_flag) m from xxfnd_application_functions
                    where feature_code = f.code group by application_code) s
               on (t.application_code = s.application_code and t.feature_code = c_into)
             when matched then update set t.managed_in_app_flag = 'Y' where s.m = 'Y' and t.managed_in_app_flag <> 'Y';
            update xxfnd_setup_types set feature_code = c_into where feature_code = f.code;
            update xxfnd_app_menu_entries set feature_code = c_into where feature_code = f.code;
            xxfnd_privilege_pkg.unregister_feature('COMMON', f.code);
        end if;
    end loop;
    update xxfnd_messages set message_text = replace(message_text, 'Data Tools - Manage', 'Platform - Manage')
     where message_code = 'XXFND_DATA_TOOL_NOT_ALLOWED' and message_text like '%Data Tools - Manage%';
    update xxfnd_features
       set feature_name = 'Platform',
           description  = 'How the platform is used and what it holds: page views, top users, errors and page performance, the data model, the data tools (test data, sample data), the audit log and the retention policies.'
     where feature_code = c_into and feature_name <> 'Platform';
    update xxfnd_privileges set privilege_name = 'Platform - View'   where privilege_code = c_into || '.VIEW'   and privilege_name <> 'Platform - View';
    update xxfnd_privileges set privilege_name = 'Platform - Manage' where privilege_code = c_into || '.MANAGE' and privilege_name <> 'Platform - Manage';
    xxfnd_util_pkg.set_install_mode(false);
    commit;
exception
    when others then
        xxfnd_util_pkg.set_install_mode(false);
        raise;
end;
/
