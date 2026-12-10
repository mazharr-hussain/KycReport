--------------------------------------------------------------------------------
-- 42 COMMON 145 (#396): one privilege set for the e-mails of a record and the notification setup. COMMON only (XXFUSION).
--   The feature NOTIFICATIONS (pages 109, 110, 116, 117; administrators) stays as the one set and is shown as
--   "Communications"; pages 45 and 46 move to it and the feature COMMUNICATIONS is retired. Its VIEW and CREATE were given to
--   every role, but pages 45 / 46 are open to every signed-in user and no code checks them; with the admin pages in the same
--   set every role would otherwise open the notification setup. COMMUNICATIONS.MANAGE was held by the holders of
--   NOTIFICATIONS.MANAGE, so nobody loses anything. The older steps (21, 26) register the old codes again on every run;
--   this step takes them away again (a re-run changes nothing).
--------------------------------------------------------------------------------
declare
    l_n pls_integer;
begin
    xxfnd_util_pkg.set_install_mode(true);
    for p in (select page_id from xxfnd_feature_pages
               where app_alias = 'COMMON' and feature_code = 'COMMUNICATIONS' and page_id in (45, 46)) loop
        xxfnd_privilege_pkg.unregister_feature_page('COMMON', p.page_id);
    end loop;
    xxfnd_privilege_pkg.register_feature_page('COMMON', 'NOTIFICATIONS', 45);
    xxfnd_privilege_pkg.register_feature_page('COMMON', 'NOTIFICATIONS', 46);
    select count(*) into l_n from xxfnd_features where feature_code = 'COMMUNICATIONS';
    if l_n > 0 then
        xxfnd_privilege_pkg.unregister_feature('COMMON', 'COMMUNICATIONS');
    end if;
    update xxfnd_features
       set feature_name = 'Communications',
           description  = 'E-mails with outside people of a record of any application (send, record a received one, history), and the notification templates, delivery rules and log.'
     where feature_code = 'NOTIFICATIONS' and feature_name <> 'Communications';
    update xxfnd_privileges
       set privilege_name = 'Communications - ' || initcap(action_code)
     where feature_code = 'NOTIFICATIONS' and privilege_name <> 'Communications - ' || initcap(action_code);
    xxfnd_util_pkg.set_install_mode(false);
    commit;
exception
    when others then
        xxfnd_util_pkg.set_install_mode(false);
        raise;
end;
/
