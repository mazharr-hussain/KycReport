# Security - guide for another application

How an application (KYC is the example) uses the COMMON feature **Security**. COMMON data is changed only through the COMMON routines named here, never with INSERT, UPDATE or DELETE. Your schema has SELECT, REFERENCES and EXECUTE on COMMON objects only (script 00c). Every registration adds what is missing and keeps what an administrator changed, so a re-run does nothing; a row of another application is refused (ORA-20186). Run registrations in your install script, after COMMON.

## 1. Register your roles, features and privileges
```sql
begin
  xxfnd_privilege_pkg.register_role('KYC', 'KYC_ANALYST', 'KYC Analyst', 'Works the cases');
  xxfnd_privilege_pkg.register_feature('KYC', 'CASES', 'Cases', p_home_page_id => 205);
  xxfnd_privilege_pkg.register_privilege('KYC', 'CASES', 'VIEW');
  xxfnd_privilege_pkg.register_privilege('KYC', 'CASES', 'MANAGE');
  xxfnd_privilege_pkg.register_feature_page('KYC', 'CASES', 205);   -- every page belongs to a feature (two or more privileges)
  xxfnd_privilege_pkg.add_role_privilege('KYC', 'KYC_ANALYST', 'CASES.VIEW');
  xxfnd_privilege_pkg.register_sod_rule('KYC', 'KYC_ANALYST', 'KYC_APPROVER');  -- one person may not hold both
end;
```
First-install grants go inside `if not xxfnd_ddl_pkg.release_applied('R10') then ... end if;` so an upgrade keeps what the console decided. A privilege that was merged in COMMON 145 (for example `WORKFLOW_MONITOR.MANAGE`) is mapped to its replacement by `add_role_privilege`; use the new name in new scripts.

## 2. Use them
Page and button authorization: the COMMON schemes `page-view`, `page-create`, `page-manage`, `page-submit` check the privilege of the page's feature. In PL/SQL: `xxfnd_privilege_pkg.has_privilege('CASES', 'MANAGE')`, `has_page_privilege`, `has_role`. Users: `xxfnd_user_pkg.assign_role(user_id, role_code)`; most of it is done by administrators on pages 103 - 108.

## 3. Which rows a role sees (data security)
```sql
begin
  xxfnd_vpd_pkg.register_dimension('KYC', 'BRANCH', 'Branch', p_value_source => 'ORGANIZATION');
  xxfnd_vpd_pkg.register_data_object('KYC', 'KYC_REQUESTS', 'Requests', 'XXCMP_REQUESTS', 'BRANCH', 'BRANCH_ID');
  xxfnd_vpd_pkg.grant_data_access('KYC', 'KYC_ANALYST', 'KYC_REQUESTS', 'OWN');   -- access level ALL, VALUES or OWN
end;
```
Older rules (`register_data_rule`) still work; both models exist side by side. COMMON applies the policy to the table; do not filter these rows in your own SQL.

## 4. Privileges for this feature
`USERS_ACCESS.VIEW / CREATE / MANAGE` (shown as "Security"; one set for users, roles, SoD and data objects): whoever manages users also manages roles and data access. Give it only to your access administrator.

## 5. Remove
`xxfnd_privilege_pkg.unregister_application('KYC')` (roles, features, privileges, rules) and `xxfnd_vpd_pkg.unregister_application('KYC')`.
