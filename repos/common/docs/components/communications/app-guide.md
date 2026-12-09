# Communications - guide for another application

How an application (KYC is the example) uses the COMMON feature **Communications**. COMMON data is changed only through the COMMON routines named here, never with INSERT, UPDATE or DELETE. Your schema has SELECT, REFERENCES and EXECUTE on COMMON objects only (script 00c). Every registration adds what is missing and keeps what an administrator changed, so a re-run does nothing; a row of another application is refused (ORA-20186). Run registrations in your install script, after COMMON.

## A. E-mails of a record (history, send, record a received one)
1. Register the entity and, so the recipients are offered, a contact source: a view in your schema with the columns `PK1_VALUE`, `CONTACT_NAME`, `EMAIL_ADDRESS`, `SELECT` granted to COMMON's schema.
```sql
begin
  xxfnd_notify_pkg.register_contact_source('KYC', 'XXCMP_PARTIES', 'XXCMP_PARTY_CONTACTS_V');
end;
```
2. Link to COMMON page **45** (history of the record: `P45_APPLICATION_CODE`, `P45_ENTITY_NAME`, `P45_PK1_VALUE`) or page **46** (write an e-mail, same items plus the direction). Use "page in a different application" links so the session checksum is added.
3. From PL/SQL: `xxfnd_notify_pkg.send_email(...)` sends and keeps an e-mail for a record, `record_received(...)` keeps one that arrived, `record_sent(...)` keeps one you sent yourself. Documents of an e-mail are kept by the attachment registration `COMMON_COMMUNICATIONS`.
Pages 45 / 46 are open to every signed-in user and show only records the user may see.

## B. Notifications (templates, events, rules)
```sql
begin
  xxfnd_notify_pkg.register_template('KYC', 'KYC_ALERT', 'Subject with #CASE#', 'Message text with #CASE#',
        p_action_label => 'Open');
end;
-- later
xxfnd_notify_pkg.send('KYC_ALERT', 'someone@example.com', p_tokens => '{"CASE":"C-100"}');
xxfnd_notify_pkg.send_to_users('KYC_ALERT', 'USER1,USER2', '{"CASE":"C-100"}');
xxfnd_notify_pkg.raise_event('TASK_ASSIGNED', p_application_code => 'KYC', p_detail_pk => '100');
```
`send` and `send_to_users` use the user's language; `raise_event` lets the delivery rules (page 116: e-mail, in-app, push; per application or for all) decide who is told. Administrators change the wording (pages 109 / 110) and read the log (page 117). The user's own list is page 43 (My Work).

## Privileges
`NOTIFICATIONS.VIEW / CREATE / MANAGE` (shown as "Communications"; administrators) for pages 109, 110, 116, 117. MANAGE also records a received e-mail.

## Remove
`unregister_template`, `unregister_contact_source`, or `unregister_application('KYC')`.
