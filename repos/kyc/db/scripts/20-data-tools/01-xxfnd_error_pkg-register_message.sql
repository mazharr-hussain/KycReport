--------------------------------------------------------------------------------
-- 20 Data tools (release 114, #327 #328). KYC only (XXCUS); install and every upgrade, after the purge and sample data
--   packages' messages are needed (the packages read them when they run). The catalogue messages of the sample data
--   package; registered through COMMON's routine, each adds only what is missing (a text an administrator changed is kept).
--   The purge's own guards are COMMON's (XXFND_PURGE_*).
--------------------------------------------------------------------------------
begin
    xxfnd_error_pkg.register_message('XXCMP_TEST_ADMIN_ONLY', 'Only the database user ADMIN may create the sample data.', -20730);
    xxfnd_error_pkg.register_message('XXCMP_TEST_CONFIRM', 'Confirmation text wrong: pass exactly ''CREATE SAMPLE KYC DATA''.', -20731);
    xxfnd_error_pkg.register_message('XXCMP_TEST_NO_APP', 'The KYC application is not installed in the workspace XXCUS.', -20732);
    xxfnd_error_pkg.register_message('XXCMP_TEST_NO_USERS',
        'No user found for: {1} - pass the user names (p_requester, p_officer, p_manager, p_head) or run kyc/db/admin/test-users.sql.', -20733);
    xxfnd_error_pkg.register_message('XXCMP_TEST_TIMEOUT', 'Timed out waiting for: {1}', -20734);
end;
/
