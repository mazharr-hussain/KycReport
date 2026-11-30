-- COMMON 137: the guards of the data purge (XXFND_PURGE_PKG). Run as XXFUSION (not ADMIN): the purge refuses; the setting
-- Allow data purge exists and is off; the guard messages are in the catalogue. Nothing is deleted.
set serveroutput on size unlimited feedback off
declare
    l_flag varchar2(1);
    l_n    pls_integer;
    procedure ok(p_label varchar2, p_cond boolean) is
    begin
        dbms_output.put_line(case when p_cond then 'PASS ' else 'FAIL ' end || p_label);
    end;
begin
    begin
        xxfnd_purge_pkg.purge_application('KYC', 'DELETE ALL KYC DATA', 'Y');
        ok('a session that is not ADMIN is refused', false);
    exception
        when others then ok('a session that is not ADMIN is refused (' || sqlcode || ')', sqlcode = -20910);
    end;
    select max(enabled_flag) into l_flag from xxfnd_lookup_values
     where lookup_type = 'XXFND_DATA_TOOLS' and lookup_code = 'ALLOW_DATA_PURGE';
    ok('the setting Allow data purge exists and is off', l_flag = 'N');
    select count(*) into l_n from xxfnd_messages where message_code in ('XXFND_PURGE_ADMIN_ONLY', 'XXFND_PURGE_CONFIRM', 'XXFND_PURGE_NOT_ALLOWED');
    ok('the three guard messages are in the catalogue', l_n = 3);
end;
/
