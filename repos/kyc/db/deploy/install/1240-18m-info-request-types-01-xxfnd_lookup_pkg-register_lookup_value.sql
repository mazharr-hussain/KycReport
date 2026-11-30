--------------------------------------------------------------------------------
-- 18m Information request types (release 110, I-122). KYC only (XXCUS); install and every upgrade.
--   The three kinds of information Compliance can ask the requester for (Request Information on the approval
--   screen) and the action the request list shows for each: Documents, Clarification, Update information.
--   Registered through COMMON's lookup and message routines; each adds only what is missing, a re-run does nothing.
--   Release 112 (I-124, #322): install mode is on while it runs, because an install from App Builder runs in an
--   APEX session, where COMMON blocks changes to the values of a system lookup type (ORA-20130).
--------------------------------------------------------------------------------
begin
    xxfnd_util_pkg.set_install_mode(true);
    xxfnd_lookup_pkg.register_lookup_type('KYC', 'KYC_INFO_REQUEST_TYPE', 'Information Request Types', 'S');
    xxfnd_lookup_pkg.register_lookup_value('KYC', 'KYC_INFO_REQUEST_TYPE', 'DOCUMENTS', 'Additional Documents Requested', 10);
    xxfnd_lookup_pkg.register_lookup_value('KYC', 'KYC_INFO_REQUEST_TYPE', 'CLARIFICATION', 'Additional Clarification Requested', 20);
    xxfnd_lookup_pkg.register_lookup_value('KYC', 'KYC_INFO_REQUEST_TYPE', 'UPDATE', 'Update to Information Request', 30);
    xxfnd_error_pkg.register_message('KYC_INFO_TYPE_REQUIRED',
        'Choose what you need from the requester: documents, clarification or an update to the information.', -20720);
    xxfnd_util_pkg.set_install_mode(false);
exception
    when others then
        xxfnd_util_pkg.set_install_mode(false);
        raise;
end;
/
