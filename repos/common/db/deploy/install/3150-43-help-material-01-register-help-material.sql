--------------------------------------------------------------------------------
-- 43 COMMON 153 (#173): Help Material. COMMON only (XXFUSION), after the table and the package.
--   The screens Help Material (188, list) and Help Material form (189) belong to Platform (privileges PLATFORM_ACTIVITY.VIEW /
--   MANAGE: administrators). The Help page (187) belongs to no feature: every signed-in user opens it from the Help entry of the
--   navigation bar (COMMON's own bar is completed here; an application registers its entry with REGISTER_MENU_ENTRY).
--   Adds only what is missing; a re-run changes nothing.
--------------------------------------------------------------------------------
begin
    xxfnd_util_pkg.set_install_mode(true);
    xxfnd_privilege_pkg.register_feature_page('COMMON', 'PLATFORM_ACTIVITY', 188, 'Help Material', 90);
    xxfnd_privilege_pkg.register_feature_page('COMMON', 'PLATFORM_ACTIVITY', 189);
    xxfnd_application_pkg.sync_menu('COMMON');   -- adds the Help entry (HELP, menu TOP_BAR) when missing
    xxfnd_util_pkg.set_install_mode(false);
    commit;
exception
    when others then
        xxfnd_util_pkg.set_install_mode(false);
        raise;
end;
/
