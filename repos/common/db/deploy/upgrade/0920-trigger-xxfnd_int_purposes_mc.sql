
create or replace trigger xxfnd_int_purposes_mc
    before insert or update on xxfnd_integration_purposes
    for each row
begin
    xxfnd_approval_pkg.apply_rules(inserting, :old.approval_status, :new.approval_status,
                                   :old.last_updated_by, :new.approved_by, :new.approved_date,
                                   'XXFND_INTEGRATION_PURPOSES');   -- release 149: approval off for the table = no hold
end;
/

