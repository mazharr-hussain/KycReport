# Platform - guide for another application

How an application (KYC is the example) uses the COMMON feature **Platform**. COMMON data is changed only through the COMMON routines named here, never with INSERT, UPDATE or DELETE. Your schema has SELECT, REFERENCES and EXECUTE on COMMON objects only (script 00c). Every registration adds what is missing and keeps what an administrator changed, so a re-run does nothing; a row of another application is refused (ORA-20186). Run registrations in your install script, after COMMON.

## 1. Your data model
```sql
begin
  xxfnd_data_model_pkg.set_object_prefix('KYC', 'XXCMP_');                       -- which objects are yours
  xxfnd_data_model_pkg.register_table_group('KYC', 'XXCMP_PARTIES', 'Parties');  -- groups on the diagram
end;
```
Pages 175 - 177 then show your tables, packages and the diagram live from the dictionary.

## 2. Data tools (reset a test environment, sample data)
Register each tool; COMMON never names your package:
```sql
begin
  xxfnd_data_tool_pkg.register_tool(
     p_application_code  => 'KYC', p_tool_code => 'PURGE', p_tool_name => 'Delete KYC data',
     p_call_block        => 'begin <your schema>.xxcmp_purge_pkg.purge_data(p_confirm => :confirm, p_dry_run => :dry_run); end;',
     p_confirm_text      => 'DELETE ALL KYC DATA', p_setting_code => 'ALLOW_DATA_PURGE',
     p_dry_run_supported => 'Y');
end;
```
An administrator runs it on page 178 (dry run first). Guards: privilege Platform - Manage, the confirm text, the setting enabled (Lookups, Data Tools Settings; off by default), one run per application at a time. Write progress with `xxfnd_util_pkg.log('text')`; the run keeps it.

## 3. Purge COMMON's rows of your application
Your own purge package calls `xxfnd_purge_pkg.purge_application(p_application_code, p_confirm => 'DELETE ALL KYC DATA', p_dry_run => 'Y', p_document_entities => ..., p_audit_tables => ...)`. It deletes only your application's COMMON transaction data (information requests, notifications, approvals, the named documents and audit rows, open workflows and tasks). Never delete XXFND_ rows yourself.

## 4. Audit
`xxfnd_audit_pkg.create_audit_trigger(...)` audits a table of yours; `set_change_reason('text')` before a change records why. Read it on page 111.

## 5. Privileges
`PLATFORM_ACTIVITY.VIEW / MANAGE` (shown as "Platform"). Give them only to administrators.
