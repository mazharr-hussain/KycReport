--------------------------------------------------------------------------------
-- 42 COMMON 145 (#403): one privilege set for Workflow. COMMON only (XXFUSION).
--   The feature WORKFLOW_SETUP stays as the one set and is shown as "Workflow". The features APPROVAL_SETUP (148, 149, 154, 155), WORKFLOW_MONITOR (141, 142) and CHANGE_APPROVALS (no page) are retired: their
--   pages (with their tabs), setup types and menu entries move to it, the roles that held them keep the same level (VIEW, CREATE,
--   MANAGE; where the new set has no matching action the role gets VIEW), and an application whose administrators maintained their setup
--   (managed-in-app switch) keeps that for the set. One set: whoever maintains the workflow setup is also a business administrator of every task (the holders of Workflow - Manage) and an approver of configuration changes, and the other way round.
--   Order: grants first, pages next, the old features last (the administrator is never without access). Older steps register
--   the old codes again on every run; this step takes them away again (a re-run changes nothing).
--------------------------------------------------------------------------------
declare
    c_into constant varchar2(30) := 'WORKFLOW_SETUP';
    l_n pls_integer;
begin
    xxfnd_util_pkg.set_install_mode(true);
    for f in (select column_value code from table(apex_t_varchar2('APPROVAL_SETUP', 'WORKFLOW_MONITOR', 'CHANGE_APPROVALS'))) loop
        select count(*) into l_n from xxfnd_features where feature_code = f.code;
        if l_n > 0 then
            merge into xxfnd_role_privileges t
            using (select distinct rp.role_code,
                          case when p.action_code in ('VIEW', 'CREATE', 'MANAGE')
                                and exists (select 1 from xxfnd_privileges q where q.privilege_code = c_into || '.' || p.action_code)
                               then p.action_code else 'VIEW' end action_code
                     from xxfnd_role_privileges rp
                     join xxfnd_privileges p on p.privilege_code = rp.privilege_code
                    where p.feature_code = f.code) s
               on (t.role_code = s.role_code and t.privilege_code = c_into || '.' || s.action_code)
             when not matched then insert (role_code, privilege_code) values (s.role_code, c_into || '.' || s.action_code);
            for p in (select page_id, tab_label, tab_sequence from xxfnd_feature_pages
                       where app_alias = 'COMMON' and feature_code = f.code) loop
                xxfnd_privilege_pkg.unregister_feature_page('COMMON', p.page_id);
                xxfnd_privilege_pkg.register_feature_page('COMMON', c_into, p.page_id, p.tab_label, p.tab_sequence);
            end loop;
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
    update xxfnd_features
       set feature_name = 'Workflow',
           description  = 'Delegations, deadlines and the process catalogue, approval rules, the workflow monitor and the approval of configuration changes.'
     where feature_code = c_into and feature_name <> 'Workflow';
    update xxfnd_privileges set privilege_name = 'Workflow - ' || initcap(action_code)
     where feature_code = c_into and privilege_name <> 'Workflow - ' || initcap(action_code);
    xxfnd_util_pkg.set_install_mode(false);
    commit;
exception
    when others then
        xxfnd_util_pkg.set_install_mode(false);
        raise;
end;
/
