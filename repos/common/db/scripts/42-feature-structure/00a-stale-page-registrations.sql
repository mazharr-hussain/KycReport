--------------------------------------------------------------------------------
-- 42 COMMON 150 (#424): before the feature restructure, page registrations of another application on the retired COMMON
-- features are removed. COMMON only.
--   On a database where KYC once registered pages under COMMON's features (KYC pages 41, 44, 45, 105 - 113, 150 - 153,
--   180 - 182, 10020 - 10023 under WORKFLOW_MONITOR, ROLES_PRIVILEGES, AUDIT_LOG, RETENTION, FLEXFIELDS, DATA_SECURITY,
--   APP_SETTINGS), those rows keep the retired feature alive: removing it stops with ORA-20196 "still used by the
--   application's data", or ORA-20187 "Feature page COMMON / 41 is not registered" (the page is KYC's, not COMMON's).
--   These pages are not in the application (COMMON's screens are used, never copied); the rows are only stale
--   registrations, so they are removed. COMMON's own page rows are not touched here (steps 01 - 09 move them to the new
--   feature). A re-run deletes nothing.
--------------------------------------------------------------------------------
begin
    xxfnd_util_pkg.set_install_mode(true);
    delete from xxfnd_feature_pages
     where upper(app_alias) <> 'COMMON'
       and feature_code in ('DOCUMENTS', 'COMMUNICATIONS', 'GIVE_FEEDBACK', 'COMMON_HOME', 'DATA_MODEL', 'DATA_TOOLS', 'AUDIT_LOG',
                            'RETENTION', 'FLEXFIELDS', 'ROLES_PRIVILEGES', 'DATA_SECURITY', 'APP_SETTINGS', 'OPTIONAL_FEATURES',
                            'APPLICATION_MENU', 'APPROVAL_SETUP', 'WORKFLOW_MONITOR', 'CHANGE_APPROVALS');
    xxfnd_util_pkg.set_install_mode(false);
    commit;
exception
    when others then
        xxfnd_util_pkg.set_install_mode(false);
        raise;
end;
/
