--------------------------------------------------------------------------------
-- 42 COMMON 145 (#395): one privilege set for the documents of a record. The feature DOCUMENTS (pages 47, 48) is retired;
--   its pages, with the new Add Documents dialog (49), belong to the feature ATTACHMENTS. COMMON only (XXFUSION).
--   Nothing is lost: pages 47 - 49 are open to every signed-in user (authorization "signed-in user", the calling page's
--   attachment registration decides who may change), and no code checks DOCUMENTS.VIEW / CREATE / MANAGE. Order: map the
--   pages first, then retire the feature (its privileges and role grants go with it); a re-run changes nothing.
--------------------------------------------------------------------------------
declare
    l_n pls_integer;
begin
    xxfnd_util_pkg.set_install_mode(true);
    -- pages 47 and 48 move to ATTACHMENTS (a mapped page is kept as it is, so the old row is taken away first)
    for p in (select page_id from xxfnd_feature_pages
               where app_alias = 'COMMON' and feature_code = 'DOCUMENTS' and page_id in (47, 48)) loop
        xxfnd_privilege_pkg.unregister_feature_page('COMMON', p.page_id);
    end loop;
    xxfnd_privilege_pkg.register_feature_page('COMMON', 'ATTACHMENTS', 47);
    xxfnd_privilege_pkg.register_feature_page('COMMON', 'ATTACHMENTS', 48);
    xxfnd_privilege_pkg.register_feature_page('COMMON', 'ATTACHMENTS', 49);
    -- the feature DOCUMENTS goes (its privileges and the role grants of them with it)
    select count(*) into l_n from xxfnd_features where feature_code = 'DOCUMENTS';
    if l_n > 0 then
        xxfnd_privilege_pkg.unregister_feature('COMMON', 'DOCUMENTS');
    end if;
    xxfnd_util_pkg.set_install_mode(false);
    commit;
exception
    when others then
        xxfnd_util_pkg.set_install_mode(false);
        raise;
end;
/
