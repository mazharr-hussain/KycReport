-- KYC 123 (#433, #435): the request wizard's documents and resume rules. A draft with no document is refused by the document rule; a
-- document makes it pass; the wizard remembers the step the requester was on (only while the request can be changed) and Edit
-- resumes there; the requester may change the documents while the request is a Draft, asked for information or rejected, also once
-- a case exists. Everything is rolled back. Needs the requesting user TKYC_REQ1 (db/admin/test-users.sql).
set serveroutput on size unlimited feedback off
declare
    l_app number;
    l_tag varchar2(20) := dbms_random.string('U', 10);
    l_a   number;
    l_txt varchar2(4000);
    l_doc number;
    procedure ok(p_label varchar2, p_cond boolean) is
    begin
        dbms_output.put_line(case when p_cond then 'PASS ' else 'FAIL ' end || p_label);
    end;
begin
    select application_id into l_app from apex_applications where workspace = 'XXCUS' and upper(alias) = 'KYC';
    apex_session.create_session(l_app, 201, 'TKYC_REQ1');
    xxcmp_request_pkg.save_request(l_a, 'NEW', null, 'ORGANIZATION', 'R123 ' || l_tag, 'AE', 'CR-' || l_tag,
                                   'PRIVATE_COMPANY', null, null, null, null, null, null, null, p_draft => 'Y',
                                   p_registration_type => 'COMMERCIAL_REGISTRATION', p_requesting_country => 'QA');

    -- the document rule (the Documents step and Submit)
    l_txt := xxcmp_request_pkg.any_document_error(l_a);
    ok('a request with no document is refused: ' || l_txt, l_txt like 'Upload the documents%');
    ok('the Documents step shows the same error', xxcmp_request_pkg.documents_error(l_a) like 'Upload the documents%');
    ok('SUBMIT_CHECK (the pages) shows it too', xxcmp_request_pkg.submit_check(l_a) is not null);
    l_doc := xxfnd_attach_pkg.add_text('XXCMP_REQUESTS', to_char(l_a), 'NOTE', 'LONG_TEXT', 'R123 note', 'A document of the request');
    ok('with a document the request is no longer refused for having none', xxcmp_request_pkg.any_document_error(l_a) is null);

    -- the wizard remembers the step; Edit resumes there
    ok('a new request resumes on step 1', xxcmp_request_pkg.resume_step(l_a) = 201);
    xxcmp_request_pkg.remember_step(l_a, 207);
    ok('the Documents step is remembered', xxcmp_request_pkg.resume_step(l_a) = 207);
    xxcmp_request_pkg.remember_step(l_a, 999);
    ok('a page that is not a wizard step is ignored', xxcmp_request_pkg.resume_step(l_a) = 207);

    -- who may change the documents
    ok('the requester changes the documents of a Draft', xxcmp_request_pkg.documents_editable(l_a) = 'Y');
    update xxcmp_requests set request_status = 'INFO_NEEDED' where request_id = l_a;
    ok('... of a request asked for information', xxcmp_request_pkg.documents_editable(l_a) = 'Y');
    update xxcmp_requests set request_status = 'SUBMITTED' where request_id = l_a;
    ok('... but not once it is submitted', xxcmp_request_pkg.documents_editable(l_a) = 'N');
    xxcmp_request_pkg.remember_step(l_a, 203);
    ok('the step is not remembered once the request is not the requester''s to change', xxcmp_request_pkg.resume_step(l_a) = 207);
    rollback;
end;
/
