--------------------------------------------------------------------------------
-- 41f COMMON 137: the guards of the data purge (XXFND_PURGE_PKG). COMMON only (XXFUSION), after 41e.
--   The setting "Allow data purge" is a value of the lookup type XXFND_DATA_TOOLS (Lookups screen): OFF when first
--   created, so no purge can run until an administrator enables it (and it is switched off again afterwards). The
--   catalogue messages of the purge guards. A re-run adds only what is missing and keeps the setting as it is.
--------------------------------------------------------------------------------
declare
    l_n pls_integer;
begin
    xxfnd_util_pkg.set_install_mode(true);
    xxfnd_lookup_pkg.register_lookup_type('COMMON', 'XXFND_DATA_TOOLS', 'Data Tools Settings', 'E',
        'Settings of the data tools (purge and sample data). Enable a value to allow it.');
    select count(*) into l_n from xxfnd_lookup_values where lookup_type = 'XXFND_DATA_TOOLS' and lookup_code = 'ALLOW_DATA_PURGE';
    if l_n = 0 then
        xxfnd_lookup_pkg.register_lookup_value('COMMON', 'XXFND_DATA_TOOLS', 'ALLOW_DATA_PURGE', 'Allow data purge', 10,
            'Enabled: an application''s data purge may run. Keep it disabled everywhere data must not be deleted.');
        update xxfnd_lookup_values set enabled_flag = 'N' where lookup_type = 'XXFND_DATA_TOOLS' and lookup_code = 'ALLOW_DATA_PURGE';
    end if;
    xxfnd_error_pkg.register_message('XXFND_PURGE_ADMIN_ONLY', 'Only the database user ADMIN may purge application data.', -20910);
    xxfnd_error_pkg.register_message('XXFND_PURGE_CONFIRM', 'Confirmation text wrong: pass exactly ''{1}''.', -20911);
    xxfnd_error_pkg.register_message('XXFND_PURGE_NOT_ALLOWED',
        'Data purge is switched off. An administrator enables the setting Allow data purge (Lookups, Data Tools Settings) first.', -20912);
    xxfnd_util_pkg.set_install_mode(false);
    commit;
exception
    when others then
        xxfnd_util_pkg.set_install_mode(false);
        raise;
end;
/
