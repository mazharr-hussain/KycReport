--------------------------------------------------------------------------------
-- 41g COMMON 139 (#333): the Data Tools feature and its guards. COMMON only (XXFUSION), after the tables and the package.
--   The feature DATA_TOOLS (Platform; page 178) with the privileges VIEW and MANAGE for COMMON administrators; the setting
--   ALLOW_SAMPLE_DATA (off until an administrator enables it, beside ALLOW_DATA_PURGE); the catalogue messages of the
--   Data Tools. Each adds only what is missing; what an administrator changed is kept.
--------------------------------------------------------------------------------
declare
    l_n pls_integer;
begin
    xxfnd_util_pkg.set_install_mode(true);
    xxfnd_privilege_pkg.register_feature(p_application_code => 'COMMON', p_feature_code => 'DATA_TOOLS',
        p_feature_name => 'Data Tools', p_feature_group => 'PLATFORM', p_display_sequence => 75, p_admin_flag => 'Y',
        p_home_page_id => 178, p_icon_css => 'fa-database',
        p_description => 'Run an application''s data tools - delete its test data, create sample data - from the COMMON app: the applications register their tools, a run is checked, queued and kept with its output.');
    xxfnd_privilege_pkg.register_privilege('COMMON', 'DATA_TOOLS', 'VIEW');
    xxfnd_privilege_pkg.register_privilege('COMMON', 'DATA_TOOLS', 'MANAGE');
    xxfnd_privilege_pkg.register_feature_page('COMMON', 'DATA_TOOLS', 178);
    xxfnd_privilege_pkg.add_role_privilege('COMMON', 'COMMON_ADMIN', 'DATA_TOOLS.VIEW');
    xxfnd_privilege_pkg.add_role_privilege('COMMON', 'COMMON_ADMIN', 'DATA_TOOLS.MANAGE');
    -- the settings (the lookup type XXFND_DATA_TOOLS exists since 41f): both off when first created
    select count(*) into l_n from xxfnd_lookup_values where lookup_type = 'XXFND_DATA_TOOLS' and lookup_code = 'ALLOW_SAMPLE_DATA';
    if l_n = 0 then
        xxfnd_lookup_pkg.register_lookup_value('COMMON', 'XXFND_DATA_TOOLS', 'ALLOW_SAMPLE_DATA', 'Allow sample data', 20,
            'Enabled: an application''s sample data may be created from the Data Tools page. Keep it disabled everywhere sample data must not be created.');
        update xxfnd_lookup_values set enabled_flag = 'N' where lookup_type = 'XXFND_DATA_TOOLS' and lookup_code = 'ALLOW_SAMPLE_DATA';
    end if;
    xxfnd_error_pkg.register_message('XXFND_DATA_TOOL_NOT_ALLOWED', 'You may not run data tools (privilege Data Tools - Manage).', -20913);
    xxfnd_error_pkg.register_message('XXFND_DATA_TOOL_UNKNOWN', 'No data tool {1} is registered.', -20914);
    xxfnd_error_pkg.register_message('XXFND_DATA_TOOL_CONFIRM', 'Confirmation text wrong: type exactly ''{1}''.', -20915);
    xxfnd_error_pkg.register_message('XXFND_DATA_TOOL_SETTING_OFF',
        'The setting {1} is off. An administrator enables it first (Lookups, Data Tools Settings).', -20916);
    xxfnd_error_pkg.register_message('XXFND_DATA_TOOL_OPTIONS', 'The options may hold letters, digits, commas, spaces and _ only.', -20917);
    xxfnd_error_pkg.register_message('XXFND_DATA_TOOL_BUSY', 'A data tool of {1} is already queued or running. Wait until it has finished.', -20918);
    xxfnd_error_pkg.register_message('XXFND_DATA_TOOL_NOT_QUEUED', 'Run {1} is not queued.', -20919);
    xxfnd_util_pkg.set_install_mode(false);
    commit;
exception
    when others then
        xxfnd_util_pkg.set_install_mode(false);
        raise;
end;
/
