-- COMMON 153 (#173): the help material. Run as XXFUSION. The table holds a guide for the COMMON pages (seeded from the user
-- guides); a session without Platform - Manage cannot change the material; the Help entry is in COMMON's navigation bar; the
-- Help Material screens belong to Platform and the Help page to no feature. Nothing is changed.
set serveroutput on size unlimited feedback off
declare
    l_n pls_integer;
    procedure ok(p_label varchar2, p_cond boolean) is
    begin
        dbms_output.put_line(case when p_cond then 'PASS ' else 'FAIL ' end || p_label);
    end;
begin
    select count(*) into l_n from xxfnd_help_material where application_code = 'COMMON' and material_kind = 'GUIDE' and enabled_flag = 'Y';
    ok('COMMON has guides from the user guides (' || l_n || ')', l_n >= 50);
    select count(*) into l_n from (select page_id from xxfnd_help_material where application_code = 'COMMON' and material_kind = 'GUIDE'
                                    group by page_id, title having count(*) > 1);
    ok('no page has the same guide twice', l_n = 0);
    begin
        l_n := xxfnd_help_pkg.save_material(null, 'COMMON', 0, 'GUIDE', 'Test', 'Test', null, 10, 'Y');
        ok('a session without Platform - Manage cannot add material', false);
    exception
        when others then ok('a session without Platform - Manage cannot add material (' || sqlcode || ')', sqlcode = -20930);
    end;
    begin
        xxfnd_help_pkg.delete_material(-1);
        ok('a session without Platform - Manage cannot delete material', false);
    exception
        when others then ok('a session without Platform - Manage cannot delete material (' || sqlcode || ')', sqlcode = -20930);
    end;
    select count(*) into l_n from xxfnd_app_menu_entries where application_code = 'COMMON' and entry_code = 'HELP' and menu_code = 'TOP_BAR';
    ok('COMMON''s navigation bar has the Help entry', l_n = 1);
    select count(*) into l_n from xxfnd_feature_pages
     where upper(app_alias) = 'COMMON' and feature_code = 'PLATFORM_ACTIVITY' and page_id in (188, 189);
    ok('Help Material (188) and its form (189) belong to Platform', l_n = 2);
    select count(*) into l_n from xxfnd_feature_pages where upper(app_alias) = 'COMMON' and page_id = 187;
    ok('the Help page (187) belongs to no feature: every signed-in user opens it', l_n = 0);
    ok('an unknown APEX application has no application code', xxfnd_help_pkg.application_code(-1) is null);
end;
/
