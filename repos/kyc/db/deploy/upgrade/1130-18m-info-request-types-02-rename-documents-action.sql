--------------------------------------------------------------------------------
-- 18m KYC 123 (#433): the requester's action for "documents requested" reads "Add / Update Documents" (was "Additional Documents
-- Requested"). KYC only (XXCUS). Through COMMON's routine (the application changes its own lookup value); only the seeded wording is
-- replaced - a meaning an administrator changed is kept. Idempotent.
--------------------------------------------------------------------------------
declare
    l_meaning xxfnd_lookup_values.meaning%type;
begin
    select max(meaning) into l_meaning from xxfnd_lookup_values
     where lookup_type = 'KYC_INFO_REQUEST_TYPE' and lookup_code = 'DOCUMENTS';
    if l_meaning = 'Additional Documents Requested' then
        xxfnd_lookup_pkg.update_lookup_value('KYC', 'KYC_INFO_REQUEST_TYPE', 'DOCUMENTS', p_meaning => 'Add / Update Documents');
    end if;
    commit;
end;
/
