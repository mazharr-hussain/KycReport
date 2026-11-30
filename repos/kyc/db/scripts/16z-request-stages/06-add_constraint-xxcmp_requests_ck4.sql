--------------------------------------------------------------------------------
-- 16z step 6 (release 110, I-122): the information request type is one of the three kinds, or empty.
-- Idempotent: added only when missing.
--------------------------------------------------------------------------------
begin
    xxfnd_ddl_pkg.add_constraint('XXCMP_REQUESTS', 'XXCMP_REQUESTS_CK4',
        q'~check (info_request_type is null or info_request_type in ('DOCUMENTS','CLARIFICATION','UPDATE'))~');
end;
/
