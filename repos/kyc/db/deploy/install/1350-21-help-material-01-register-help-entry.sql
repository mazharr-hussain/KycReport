--------------------------------------------------------------------------------
-- 21 KYC 123 (#450): the Help entry in KYC's navigation bar. KYC only (XXCUS), after 18j and COMMON 153.
--   Help (COMMON page 187) opens the guide, manual and video of the page the user is on, from COMMON's Help Material. Registered
--   through COMMON's routine (only a missing entry: what an administrator changed on the Application Menu screen is kept).
-- Idempotent.
--------------------------------------------------------------------------------
begin
    xxfnd_application_pkg.register_menu_entry('KYC', 'TB_HELP', 'Help', 'COMMON_PAGE', 187, null, 'fa-question-circle-o', 6, null, 'TOP_BAR');
    commit;
end;
/
