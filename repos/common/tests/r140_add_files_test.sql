-- Release 140 checks (run as XXFUSION): XXFND_ATTACH_PKG.ADD_FILES (several files at once). Changes are rolled back.
-- Real uploads need an APEX session (temp files), so this checks the package and the empty / refused cases.
set serveroutput on feedback off
declare
    l_n number;
    procedure check_(p_ok in boolean, p_text in varchar2) is
    begin
        dbms_output.put_line(case when p_ok then 'PASS ' else 'FAIL ' end || p_text);
    end check_;
begin
    select count(*) into l_n from user_objects
     where object_name = 'XXFND_ATTACH_PKG' and object_type in ('PACKAGE', 'PACKAGE BODY') and status = 'VALID';
    check_(l_n = 2, 'XXFND_ATTACH_PKG is valid');
    select count(*) into l_n from user_arguments
     where package_name = 'XXFND_ATTACH_PKG' and object_name = 'ADD_FILES' and argument_name = 'P_TEMP_FILE_NAMES';
    check_(l_n = 1, 'ADD_FILES exists');
    check_(xxfnd_attach_pkg.add_files('X', '1', 'X', null) = 0, 'no file names: nothing added');
    begin
        l_n := xxfnd_attach_pkg.add_files('X', '1', 'X', 'no_such_temp_file');
        check_(false, 'an unknown temp file is refused');
    exception when others then
        check_(true, 'an unknown temp file is refused');
    end;
    rollback;
end;
/
