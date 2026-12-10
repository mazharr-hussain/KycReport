# Attachments - guide for another application

How an application (KYC is the example) uses the COMMON feature **Attachments**. COMMON data is changed only through the COMMON routines named here, never with INSERT, UPDATE or DELETE. Your schema has SELECT, REFERENCES and EXECUTE on COMMON objects only (script 00c). Every registration adds what is missing and keeps what an administrator changed, so a re-run does nothing; a row of another application is refused (ORA-20186). Run registrations in your install script, after COMMON.

## 1. Register what can hold documents (once, in your install script)
```sql
begin
  -- the record: entity name, its table, its key column, a display name
  xxfnd_attach_pkg.register_entity('KYC', 'XXCMP_PARTIES', 'XXCMP_PARTIES', 'PARTY_ID', 'Party');
  -- the kinds of document (limits are optional)
  xxfnd_attach_pkg.register_category('KYC', 'TRADE_LICENCE', 'Trade licence',
        p_has_expiry_flag => 'Y', p_max_file_size_mb => 10, p_allowed_file_types => 'pdf,jpg,png');
  -- the page and region that show the documents: who may add / replace / remove there
  xxfnd_attach_pkg.register_attachment_page('KYC', 'KYC_PARTY', 'Party documents', 211, 'PARTY_DOCS',
        'party_documents', 'XXCMP_PARTIES', 'P211_PARTY_ID');
end;
```
The record must be visible to the signed-in user under your data security (`record_visible`); an unregistered entity shows nothing.

## 2. Show the documents of a record
Add a button or link on your page: link type "page in a different application", `app: COMMON`, page **47**, items `P47_APP_ALIAS` (= `&APP_ALIAS.`), `P47_SOURCE_PAGE` (your page), `P47_SOURCE_REGION` (the region from the registration), `P47_ENTITY_NAME`, `P47_PK1_VALUE`. Page 47 lists the documents, opens them, replaces a document with a new version (page 48, a dialog like page 49) and removes one, as far as the registration allows. Add Document opens the **Add Documents dialog (page 49)**, which takes the same five values (`P49_...`), several files at once and a category; the file name is the title. Refresh your list when the dialog closes (dynamic action "After Close Dialog"). Replace works the same way: open page 48 as a dialog with the five values and `P48_ATTACHED_DOCUMENT_ID`.

## 3. From PL/SQL
`add_file`, `add_files` (colon-separated temp file names, all or none), `add_text`, `add_version`, `remove`, `copy_attachments(p_from_entity, p_from_pk1, p_to_entity, p_to_pk1)`, `move_documents(p_entity_name, p_from_pk1, p_to_pk1)` (for example when two parties are merged), `download_checked(p_document_id)`. Changes from a screen go through `assert_change` (the registration permits it, the user may see the record).

## 4. Privileges
Pages 47 - 49 are open to every signed-in user; the record and the registration decide. Pages 130 - 137 (setup) use `ATTACHMENTS.VIEW / CREATE / MANAGE` (administrators).

## 5. Remove
`unregister_attachment_page`, `unregister_category`, `unregister_entity`, or all at once `unregister_application('KYC')`.
