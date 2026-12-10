--------------------------------------------------------------------------------
-- 42 COMMON 148 (#415): before the feature restructure, the COMMON features it touches belong to COMMON. COMMON only.
--   On a database where an application once registered the same feature codes (e.g. KYC registered MY_TASKS, AUDIT_LOG,
--   FLEXFIELDS, ...), the owner of the feature row is that application, and the COMMON routines of steps 01 - 09 refuse to
--   change another application's rows (ORA-20186). These features are COMMON's (pages of the COMMON application); nothing of
--   the other application is changed. A re-run changes nothing.
--------------------------------------------------------------------------------
declare
    l_common number;
begin
    xxfnd_util_pkg.set_install_mode(true);
    select application_id into l_common from xxfnd_applications where application_code = 'COMMON';
    update xxfnd_features
       set application_id = l_common
     where feature_code in ('ATTACHMENTS', 'NOTIFICATIONS', 'USAGE_FEEDBACK', 'MY_TASKS', 'PLATFORM_ACTIVITY', 'LOOKUPS',
                            'USERS_ACCESS', 'APPLICATIONS', 'WORKFLOW_SETUP',
                            'DOCUMENTS', 'COMMUNICATIONS', 'GIVE_FEEDBACK', 'COMMON_HOME', 'DATA_MODEL', 'DATA_TOOLS', 'AUDIT_LOG',
                            'RETENTION', 'FLEXFIELDS', 'ROLES_PRIVILEGES', 'DATA_SECURITY', 'APP_SETTINGS', 'OPTIONAL_FEATURES',
                            'APPLICATION_MENU', 'APPROVAL_SETUP', 'WORKFLOW_MONITOR', 'CHANGE_APPROVALS')
       and application_id is not null and application_id <> l_common;
    xxfnd_util_pkg.set_install_mode(false);
    commit;
exception
    when others then
        xxfnd_util_pkg.set_install_mode(false);
        raise;
end;
/
