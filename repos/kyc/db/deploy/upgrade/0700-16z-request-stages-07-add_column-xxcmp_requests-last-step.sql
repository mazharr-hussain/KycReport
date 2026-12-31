--------------------------------------------------------------------------------
-- 16z KYC 123 (#433): XXCMP_REQUESTS.LAST_STEP - the page of the request wizard the requester was last on (201 counterparty, 204 risk
-- scoring questions, 207 documents, 203 review and submit): Edit opens the request there instead of on the first step. KYC only
-- (XXCUS). Runs before the request package body (16r), which reads it. Idempotent: the column is added only when missing.
--------------------------------------------------------------------------------
begin
    xxfnd_ddl_pkg.add_column('XXCMP_REQUESTS', 'LAST_STEP', 'number(4)');
    execute immediate q'~comment on column xxcmp_requests.last_step is 'KYC 123: the page of the request wizard the requester was last on (201, 204, 207, 203); Edit resumes there.'~';
end;
/
