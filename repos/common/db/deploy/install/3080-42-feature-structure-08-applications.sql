--------------------------------------------------------------------------------
-- 42 COMMON 145 (#394): one privilege set for Applications. COMMON only (XXFUSION).
--   The feature APPLICATIONS stays as the one set and is shown as "Applications". The features APP_SETTINGS (10022, 10023), OPTIONAL_FEATURES (10020, 10021) and APPLICATION_MENU (167 - 169) are retired: their
--   pages (with their tabs), setup types and menu entries move to it, the roles that held them keep the same level (VIEW, CREATE,
--   MANAGE; where the new set has no matching action the role gets VIEW), and an application whose administrators maintained their setup
--   (managed-in-app switch) keeps that for the set. One set: whoever manages the registered applications also manages the application settings, the optional features and the menus (the System Administrator of KYC, which held Application Settings, now holds Applications).
--   Order: grants first, pages next, the old features last (the administrator is never without access). Older steps register
--   the old codes again on every run; this step takes them away again (a re-run changes nothing).
--------------------------------------------------------------------------------
declare
    c_into constant varchar2(30) := 'APPLICATIONS';
    l_n pls_integer;
begin
    xxfnd_util_pkg.set_install_mode(true);
    for f in (select column_value code from table(apex_t_varchar2('APP_SETTINGS', 'OPTIONAL_FEATURES', 'APPLICATION_MENU'))) loop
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
       set feature_name = 'Applications',
           description  = 'Registered applications, their setup types, subscriptions and journey, the application settings and optional features of each, and the menu of every application.'
     where feature_code = c_into and feature_name <> 'Applications';
    update xxfnd_privileges set privilege_name = 'Applications - ' || initcap(action_code)
     where feature_code = c_into and privilege_name <> 'Applications - ' || initcap(action_code);
    xxfnd_util_pkg.set_install_mode(false);
    commit;
exception
    when others then
        xxfnd_util_pkg.set_install_mode(false);
        raise;
end;
/
