# Applications - guide for another application

How an application (KYC is the example) uses the COMMON feature **Applications**. COMMON data is changed only through the COMMON routines named here, never with INSERT, UPDATE or DELETE. Your schema has SELECT, REFERENCES and EXECUTE on COMMON objects only (script 00c). Every registration adds what is missing and keeps what an administrator changed, so a re-run does nothing; a row of another application is refused (ORA-20186). Run registrations in your install script, after COMMON.

## 1. Register the application
```sql
begin
  xxfnd_application_pkg.onboard(p_apex_application_id => 134, p_application_code => 'KYC',
                                p_description => 'Know your customer');
end;
```
Do this first (or run `db/admin/onboard-application.sql`). It grants your schema the COMMON objects and creates the application's menu rows. Nothing else works for an unregistered application (ORA-20180).

## 2. Your menu
`xxfnd_application_pkg.ensure_menu(p_application_code)` creates the standard entries; `save_menu_entry(p_application_code, p_entry_code, p_label, p_display_sequence, p_icon_css, p_enabled_flag)` renames, orders or switches an entry. Administrators do the same on pages 167 / 168; page 169 lists every page and who uses it.

## 3. Settings and optional features
- Your own APEX application settings and the build options named "Feature - ..." are changed on COMMON pages 10022 / 10023 and 10020 / 10021 (routines `xxfnd_app_setting_pkg.set_value`, `set_feature_status`; they change the running application only).
- Setup types (page 162 / 163) decide whether a COMMON setup list (lookups, flexfields, ...) is kept at instance level, per application, or both; ask an administrator, do not write rows.

## 4. Link to COMMON screens
Use link type "page in a different application" (`app: COMMON`, same session). Setup pages are opened from your own menu with `xxfnd_application_pkg.setup_page_url(p_page_id)`; never copy a COMMON page.

## 5. Privileges
`APPLICATIONS.VIEW / CREATE / MANAGE` (one set for pages 160, 162 - 169 and 10020 - 10023). Give them to your administrator role with `xxfnd_privilege_pkg.add_role_privilege` (see Security).

## 6. Remove
`xxfnd_application_pkg.delete_application(p_application_code)` (refused while rows are in use).
