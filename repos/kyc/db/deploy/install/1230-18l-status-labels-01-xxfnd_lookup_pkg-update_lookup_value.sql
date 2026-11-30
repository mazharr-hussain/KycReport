--------------------------------------------------------------------------------
-- 18l Request status labels (release 110, I-121). KYC only (XXCUS); install and every upgrade.
--   Business review of the KYC Requests list: Under Review is shown as "In Review" and Pending Information as
--   "Awaiting Information". The status codes do not change. Changed through COMMON's routine for an application's
--   own lookup value (UPDATE_LOOKUP_VALUE); a re-run sets the same label again.
--------------------------------------------------------------------------------
begin
    xxfnd_lookup_pkg.update_lookup_value('KYC', 'KYC_REQUEST_STATUS', 'UNDER_REVIEW', p_meaning => 'In Review');
    xxfnd_lookup_pkg.update_lookup_value('KYC', 'KYC_REQUEST_STATUS', 'INFO_NEEDED', p_meaning => 'Awaiting Information');
end;
/
