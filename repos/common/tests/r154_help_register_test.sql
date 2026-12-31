-- COMMON 154 (#448): an application registers its help material (XXFND_HELP_PKG.REGISTER_MATERIAL). Run as XXFUSION (COMMON may act
-- for any application). Adds a guide once and keeps it when called again; refuses an unregistered application and a guide without
-- text; leaves nothing behind.
set serveroutput on size unlimited feedback off
declare
    l_n pls_integer;
    procedure ok(p_label varchar2, p_cond boolean) is
    begin
        dbms_output.put_line(case when p_cond then 'PASS ' else 'FAIL ' end || p_label);
    end;
begin
    delete from xxfnd_help_material where application_code = 'COMMON' and page_id = 99154;
    xxfnd_help_pkg.register_material('COMMON', 99154, 'GUIDE', 'Test guide', 'Text one');
    xxfnd_help_pkg.register_material('COMMON', 99154, 'GUIDE', 'Test guide changed', 'Text two');
    select count(*) into l_n from xxfnd_help_material where application_code = 'COMMON' and page_id = 99154 and material_kind = 'GUIDE';
    ok('a second call keeps the first material of the page and kind (' || l_n || ' row)', l_n = 1);
    select count(*) into l_n from xxfnd_help_material where application_code = 'COMMON' and page_id = 99154 and content = 'Text one';
    ok('the first text is the one kept', l_n = 1);
    xxfnd_help_pkg.register_material('COMMON', 99154, 'VIDEO', 'Test video', null, 'https://example.invalid/v.mp4');
    select count(*) into l_n from xxfnd_help_material where application_code = 'COMMON' and page_id = 99154;
    ok('a video of the same page is added beside the guide', l_n = 2);
    begin
        xxfnd_help_pkg.register_material('NOT_AN_APP', 0, 'GUIDE', 'x', 'x');
        ok('an application that is not registered is refused', false);
    exception
        when others then ok('an application that is not registered is refused (' || sqlcode || ')', sqlcode <> 0);
    end;
    begin
        xxfnd_help_pkg.register_material('COMMON', 99154, 'MANUAL', 'No text', null);
        ok('a manual without text is refused', false);
    exception
        when others then ok('a manual without text is refused (' || sqlcode || ')', sqlcode = -20935);
    end;
    rollback;
    select count(*) into l_n from xxfnd_help_material where application_code = 'COMMON' and page_id = 99154;
    ok('nothing is left behind', l_n = 0);
end;
/
