# Feedback - guide for another application

How an application (KYC is the example) uses the COMMON feature **Feedback**. COMMON data is changed only through the COMMON routines named here, never with INSERT, UPDATE or DELETE. Your schema has SELECT, REFERENCES and EXECUTE on COMMON objects only (script 00c). Every registration adds what is missing and keeps what an administrator changed, so a re-run does nothing; a row of another application is refused (ORA-20186). Run registrations in your install script, after COMMON.

## 1. Offer the feedback form
Add a "Feedback" entry to your navigation bar (the menu entry `GIVE_FEEDBACK` of `XXFND_APP_MENU_V` does this) that opens COMMON page **173** as a modal dialog: link type "page in a different application", `app: COMMON`, items `P173_APPLICATION_ID` (`&APP_ID.`) and `P173_PAGE_ID` (`&APP_PAGE_ID.`). The user types the feedback; it is stored with the application and page. Every signed-in user may open it.

## 2. Who reads it
Administrators open pages 171 (feedback of every application) and 172 (follow-up) in COMMON. Give your support role the privilege `USAGE_FEEDBACK.VIEW / MANAGE` (shown as "Feedback") with `xxfnd_privilege_pkg.add_role_privilege('KYC', 'SYSTEM_ADMIN', 'USAGE_FEEDBACK.MANAGE')`; KYC does this for its System Administrator.

## 3. Rules
- Nothing to register, no tables of your own.
- Do not build a feedback page of your own.
