-- Schema: ADMIN
-- KYC test fixture 1 (pipeline step 7.2 runs every file of tests/setup first): the KYC test users, as ADMIN (creating APEX
-- accounts outside an APEX session needs APEX instance rights). The same script as the browser test's step 8.1, which runs
-- in parallel (job 8), so the two take one database lock: only one of them creates the users at a time. Re-runnable.
set serveroutput on feedback off
declare
    l_handle varchar2(128);
    l_result integer;
begin
    dbms_lock.allocate_unique('XXCI_TEST_USERS', l_handle);
    l_result := dbms_lock.request(l_handle, dbms_lock.x_mode, 900, false);   -- held until this session ends
    if l_result not in (0, 4) then
        raise_application_error(-20001, 'the lock of the test users could not be taken (' || l_result || ')');
    end if;
exception
    when others then   -- no lock (e.g. no execute on DBMS_LOCK): the users are made anyway, as before
        dbms_output.put_line('info: no lock for the test users: ' || substr(sqlerrm, 1, 200));
end;
/
@@../../db/admin/test-users.sql
