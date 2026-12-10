--------------------------------------------------------------------------------
-- 42 COMMON 145 (#399): one privilege set for My Work (the user's tasks, notifications and the COMMON Home). COMMON only.
--   The feature MY_TASKS (pages 40, 43, 143, 144; every role: VIEW and MANAGE) stays as the one set and is shown as
--   "My Work". The COMMON Home (page 1) was its own feature COMMON_HOME (VIEW, administrators only; it decides who is sent to
--   page 1 after sign-in). It becomes the privilege MY_TASKS.CREATE ("See the COMMON Home"), given to the roles that held
--   COMMON_HOME.VIEW; every role keeps VIEW and MANAGE and is NOT given CREATE. Page 1 moves to MY_TASKS and COMMON_HOME is
--   retired. Step 20 registers COMMON_HOME again on every run; this step takes it away again (a re-run changes nothing).
--------------------------------------------------------------------------------
declare
    l_n pls_integer;
begin
    xxfnd_util_pkg.set_install_mode(true);
    xxfnd_privilege_pkg.register_privilege('COMMON', 'MY_TASKS', 'CREATE', 'My Work - See the COMMON Home');
    -- the roles that could see the COMMON Home keep it (before the old feature goes)
    merge into xxfnd_role_privileges t
    using (select rp.role_code from xxfnd_role_privileges rp where rp.privilege_code = 'COMMON_HOME.VIEW') s
       on (t.role_code = s.role_code and t.privilege_code = 'MY_TASKS.CREATE')
     when not matched then insert (role_code, privilege_code) values (s.role_code, 'MY_TASKS.CREATE');
    for p in (select page_id from xxfnd_feature_pages
               where app_alias = 'COMMON' and feature_code = 'COMMON_HOME' and page_id = 1) loop
        xxfnd_privilege_pkg.unregister_feature_page('COMMON', p.page_id);
    end loop;
    xxfnd_privilege_pkg.register_feature_page('COMMON', 'MY_TASKS', 1);
    select count(*) into l_n from xxfnd_features where feature_code = 'COMMON_HOME';
    if l_n > 0 then
        xxfnd_privilege_pkg.unregister_feature('COMMON', 'COMMON_HOME');
    end if;
    update xxfnd_features
       set feature_name = 'My Work',
           description  = 'The tasks and notifications of the signed-in user from every application, and the COMMON Home for the roles that may see it.'
     where feature_code = 'MY_TASKS' and feature_name <> 'My Work';
    update xxfnd_privileges set privilege_name = 'My Work - View'   where privilege_code = 'MY_TASKS.VIEW'   and privilege_name <> 'My Work - View';
    update xxfnd_privileges set privilege_name = 'My Work - Manage' where privilege_code = 'MY_TASKS.MANAGE' and privilege_name <> 'My Work - Manage';
    xxfnd_util_pkg.set_install_mode(false);
    commit;
exception
    when others then
        xxfnd_util_pkg.set_install_mode(false);
        raise;
end;
/
