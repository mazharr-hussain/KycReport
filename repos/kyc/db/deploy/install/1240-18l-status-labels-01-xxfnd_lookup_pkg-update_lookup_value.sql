--------------------------------------------------------------------------------
-- 18l Request status labels (release 110, I-121). KYC only (XXCUS); install and every upgrade.
--   Business review of the KYC Requests list: Under Review is shown as "In Review" and Pending Information as
--   "Awaiting Information". The status codes do not change. Changed through COMMON's routine for an application's
--   own lookup value (UPDATE_LOOKUP_VALUE); a re-run sets the same label again.
--   Release 118 (#354): Submitted is shown as "Under Document Review" and Under Review as "Under Report Production".
--   Release 112 (I-124, #322): install mode is on while it runs, because an install from App Builder runs in an
--   APEX session, where COMMON blocks changes to the values of a system lookup type (ORA-20130).
--------------------------------------------------------------------------------
begin
    xxfnd_util_pkg.set_install_mode(true);
    xxfnd_lookup_pkg.update_lookup_value('KYC', 'KYC_REQUEST_STATUS', 'SUBMITTED', p_meaning => 'Under Document Review');
    xxfnd_lookup_pkg.update_lookup_value('KYC', 'KYC_REQUEST_STATUS', 'UNDER_REVIEW', p_meaning => 'Under Report Production');
    xxfnd_lookup_pkg.update_lookup_value('KYC', 'KYC_REQUEST_STATUS', 'INFO_NEEDED', p_meaning => 'Awaiting Information');
    xxfnd_util_pkg.set_install_mode(false);
exception
    when others then
        xxfnd_util_pkg.set_install_mode(false);
        raise;
end;
/
