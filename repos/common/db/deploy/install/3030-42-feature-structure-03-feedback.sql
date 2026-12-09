--------------------------------------------------------------------------------
-- 42 COMMON 145 (#397): one privilege set for feedback. COMMON only (XXFUSION).
--   The feature USAGE_FEEDBACK (pages 171, 172; administrators) stays as the one set and is shown as "Feedback"; page 173
--   (Give Feedback) moves to it and the feature GIVE_FEEDBACK is retired. Its VIEW and CREATE were given to every role, but
--   page 173 is open to every signed-in user and no code checks them (the menu entry GIVE_FEEDBACK is a menu entry, not a
--   privilege). Step 27 registers the old code again on every run; this step takes it away again (a re-run changes nothing).
--------------------------------------------------------------------------------
declare
    l_n pls_integer;
begin
    xxfnd_util_pkg.set_install_mode(true);
    for p in (select page_id from xxfnd_feature_pages
               where app_alias = 'COMMON' and feature_code = 'GIVE_FEEDBACK' and page_id = 173) loop
        xxfnd_privilege_pkg.unregister_feature_page('COMMON', p.page_id);
    end loop;
    xxfnd_privilege_pkg.register_feature_page('COMMON', 'USAGE_FEEDBACK', 173);
    select count(*) into l_n from xxfnd_features where feature_code = 'GIVE_FEEDBACK';
    if l_n > 0 then
        xxfnd_privilege_pkg.unregister_feature('COMMON', 'GIVE_FEEDBACK');
    end if;
    update xxfnd_features
       set feature_name = 'Feedback',
           description  = 'Everyone gives feedback on the page they are on, in any application; the feedback people gave on every registered application and its follow-up are read and followed up here.'
     where feature_code = 'USAGE_FEEDBACK' and feature_name <> 'Feedback';
    update xxfnd_privileges
       set privilege_name = 'Feedback - ' || initcap(action_code)
     where feature_code = 'USAGE_FEEDBACK' and privilege_name <> 'Feedback - ' || initcap(action_code);
    xxfnd_util_pkg.set_install_mode(false);
    commit;
exception
    when others then
        xxfnd_util_pkg.set_install_mode(false);
        raise;
end;
/
