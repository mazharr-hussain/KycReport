# Integrations - guide for another application

How an application (KYC is the example) uses the COMMON feature **Integrations**. COMMON data is changed only through the COMMON routines named here, never with INSERT, UPDATE or DELETE. Your schema has SELECT, REFERENCES and EXECUTE on COMMON objects only (script 00c). Every registration adds what is missing and keeps what an administrator changed, so a re-run does nothing; a row of another application is refused (ORA-20186). Run registrations in your install script, after COMMON.

## 1. Register what you call
```sql
begin
  xxfnd_integration_pkg.register_purpose('KYC', 'SCREENING', 'Sanctions / PEP screening',
        p_capture_method => 'MANUAL');
end;
```
A purpose says why a server is called. Registered by a script it is approved; created on the screen it waits for a second person (maker-checker). An administrator then connects it to a server (page 120 / 121: base URL, web credential) and, optionally, a REST data source (page 122 / 123).

## 2. Call it
```sql
declare l_answer clob;
begin
  l_answer := xxfnd_integration_pkg.call(p_purpose_code => 'SCREENING', p_http_method => 'POST',
                  p_path => '/screen', p_body => l_json, p_entity_name => 'XXCMP_PARTIES', p_pk1_value => '100');
end;
```
Every call is logged (page 124 / 125: status, who, record) and a failed one can be retried by an administrator (`retry`). A failed call raises ORA-20311 with the HTTP status. Do not call servers with your own `APEX_WEB_SERVICE` code, and do not keep credentials in your tables.

## 3. Privileges
`INTEGRATIONS.VIEW / CREATE / MANAGE` (administrators) for pages 120 - 125; MANAGE retries a call and tests a connection.

## 4. Remove
`unregister_purpose('KYC', 'SCREENING')` or `unregister_application('KYC')`.
