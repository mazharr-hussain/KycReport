# Reference Data - guide for another application

How an application (KYC is the example) uses the COMMON feature **Reference Data**. COMMON data is changed only through the COMMON routines named here, never with INSERT, UPDATE or DELETE. Your schema has SELECT, REFERENCES and EXECUTE on COMMON objects only (script 00c). Every registration adds what is missing and keeps what an administrator changed, so a re-run does nothing; a row of another application is refused (ORA-20186). Run registrations in your install script, after COMMON.

## 1. Lookups (lists of values)
```sql
begin
  xxfnd_lookup_pkg.register_lookup_type('KYC', 'RISK_TIER', 'Risk Tiers', 'S');
  xxfnd_lookup_pkg.register_lookup_value('KYC', 'RISK_TIER', 'HIGH', 'High', 30, p_meaning_ar => '...');
end;
```
Use them in pages with a LOV on `xxfnd_lookup_values_vl`; in PL/SQL `lookup_meaning(type, code)`, `is_valid_lookup`, `assert_lookup(type, code, label)`. The customization level (third argument) says what an administrator may change. The shared LOV `jurisdiction` is a COMMON LOV you may reference (`@/135/lov-jurisdiction`).

## 2. Value sets and descriptive flexfields (extra fields without a table change)
```sql
begin
  xxfnd_dff_pkg.register_value_set('KYC', 'KYC_COUNTRY', 'Countries', p_validation_type => 'TABLE', p_table_query => '...');
  xxfnd_dff_pkg.register_flexfield('KYC', 'PARTY_DFF', 'XXCMP_PARTIES', 'PARTY_ID', 'Party extra fields',
        p_context_column_name => 'ATTRIBUTE_CATEGORY');
  xxfnd_dff_pkg.register_context('KYC', 'PARTY_DFF', 'COMPANY', 'Company');
end;
```
The table needs the generic attribute columns. On the page: `xxfnd_dff_pkg.render(table, pk)` returns the region, `validate(...)` checks the entered values, `save(...)` stores them. Administrators add contexts and segments on pages 150 - 153 without a release.

## 3. Privileges
`LOOKUPS.VIEW / CREATE / MANAGE` (shown as "Reference Data"; one set for lookups, value sets and flexfields). If IT sets the setup "managed in the application", your administrators with this privilege maintain the rows of your application only.
