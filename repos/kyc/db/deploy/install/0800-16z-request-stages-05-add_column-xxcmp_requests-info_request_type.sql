--------------------------------------------------------------------------------
-- 16z step 5 (release 110, I-122): XXCMP_REQUESTS.INFO_REQUEST_TYPE - what Compliance asked the requester for when it
-- pressed Request Information on the approval screen (DOCUMENTS, CLARIFICATION or UPDATE; lookup
-- KYC_INFO_REQUEST_TYPE). The request list shows the matching action while the request is in Awaiting Information.
-- Runs before the request package body (16r), which writes it.
-- Idempotent: the column is added only when missing.
--------------------------------------------------------------------------------
begin
    xxfnd_ddl_pkg.add_column('XXCMP_REQUESTS', 'INFO_REQUEST_TYPE', 'varchar2(20)');
    execute immediate q'~comment on column xxcmp_requests.info_request_type is 'Release 110: the kind of information Compliance asked for (DOCUMENTS, CLARIFICATION, UPDATE); lookup KYC_INFO_REQUEST_TYPE.'~';
end;
/
