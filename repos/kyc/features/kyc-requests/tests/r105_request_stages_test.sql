-- KYC 105 (request stages, stage 1 Assign): the requesting country is required; no duplicate check on the request form;
-- the request follows its case (Under Review, In Approval, Information Needed, Approved / Rejected); the submit message;
-- Assign is refused for a task that is not the request's; KYC 107: cancel after submit. Everything is rolled back.
-- Needs the requesting user TKYC_REQ1 (Finance; db/admin/test-users.sql).
set serveroutput on size unlimited feedback off
declare
    l_app number;
    l_tag varchar2(20) := dbms_random.string('U', 10);
    l_a   number;
    l_b   number;
    l_c   number;
    l_txt varchar2(4000);
    l_st  varchar2(30);
    l_doc number;
    l_n   number;

    procedure ok(p_label varchar2, p_cond boolean) is
    begin
        dbms_output.put_line(case when p_cond then 'PASS ' else 'FAIL ' end || p_label);
    end;
    function rule(p_country varchar2) return varchar2 is
    begin
        return xxcmp_request_pkg.request_error(null, 'NEW', null, 'ORGANIZATION', 'R105 ' || l_tag, 'AE', 'CR-' || l_tag,
                                               'PRIVATE_COMPANY', null, null, null, null,
                                               p_registration_type => 'COMMERCIAL_REGISTRATION',
                                               p_business_relationship => 'VENDOR', p_requesting_country => p_country);
    end rule;
    function status(p_id number) return varchar2 is
        l varchar2(30);
    begin
        select request_status into l from xxcmp_requests where request_id = p_id;
        return l;
    end status;
begin
    select application_id into l_app from apex_applications where workspace = 'XXCUS' and upper(alias) = 'KYC';
    apex_session.create_session(l_app, 201, 'TKYC_REQ1');

    l_txt := rule(null);
    ok('the requesting country is required: ' || l_txt, l_txt = 'Choose the requesting country.');
    ok('with a country the request is accepted', rule('QA') is null);

    -- two requests for the same counterparty: no duplicate check (Compliance decides on the match)
    xxcmp_request_pkg.save_request(l_a, 'NEW', null, 'ORGANIZATION', 'R105 ' || l_tag, 'AE', 'CR-' || l_tag,
                                   'PRIVATE_COMPANY', null, null, null, null, null, null, null, p_draft => 'Y',
                                   p_registration_type => 'COMMERCIAL_REGISTRATION', p_requesting_country => 'QA');
    xxcmp_request_pkg.save_request(l_b, 'NEW', null, 'ORGANIZATION', 'R105 ' || l_tag, 'AE', 'CR-' || l_tag,
                                   'PRIVATE_COMPANY', null, null, null, null, null, null, null, p_draft => 'Y',
                                   p_registration_type => 'COMMERCIAL_REGISTRATION', p_requesting_country => 'QA');
    ok('a second request for the same registration is saved', l_b is not null and l_b <> l_a);
    select requesting_country into l_st from xxcmp_requests where request_id = l_a;
    ok('the requesting country is stored', l_st = 'QA');
    ok('a new request is Draft', status(l_a) = 'DRAFT');
    ok('KYC 112 (#329): the stages bar is hidden for a Draft', xxcmp_request_pkg.stage_bar_shown(l_a) = 'N');

    -- the request follows its case
    xxcmp_request_pkg.case_changed(l_a, 'INVESTIGATION');
    ok('case under investigation = Under Review', status(l_a) = 'UNDER_REVIEW');
    ok('KYC 112 (#329): the stages bar is shown once the request is past Draft', xxcmp_request_pkg.stage_bar_shown(l_a) = 'Y');
    xxcmp_request_pkg.case_changed(l_a, 'PENDING_APPROVAL');
    ok('case submitted for approval = In Approval', status(l_a) = 'IN_APPROVAL');
    xxcmp_request_pkg.case_changed(l_a, 'PENDING_INFORMATION');
    ok('case question = Information Needed', status(l_a) = 'INFO_NEEDED');
    -- KYC 110 (I-125): the documents attached to a request are the request's; when it is approved they are copied to the party
    l_doc := xxfnd_attach_pkg.add_text('XXCMP_REQUESTS', to_char(l_a), 'WEB_LINK', 'WEB_PAGE', 'R111 approved ' || l_tag,
                                       p_url => 'https://example.com/approved');
    l_doc := xxfnd_attach_pkg.add_text('XXCMP_REQUESTS', to_char(l_b), 'WEB_LINK', 'WEB_PAGE', 'R111 rejected ' || l_tag,
                                       p_url => 'https://example.com/rejected');
    xxfnd_vpd_pkg.begin_trusted;
    select count(*) into l_n from xxfnd_attached_documents_v where entity_name = 'XXCMP_PARTIES' and title like 'R111 %' || l_tag;
    xxfnd_vpd_pkg.end_trusted;
    ok('before the decision the party has none of the request documents', l_n = 0);
    xxcmp_request_pkg.case_changed(l_a, 'APPROVED');
    ok('case approved = Approved', status(l_a) = 'APPROVED');
    xxcmp_request_pkg.case_changed(l_b, 'REJECTED');
    ok('case rejected = Rejected', status(l_b) = 'REJECTED');
    xxfnd_vpd_pkg.begin_trusted;
    select count(*) into l_n from xxfnd_attached_documents_v
     where entity_name = 'XXCMP_PARTIES' and title = 'R111 approved ' || l_tag;
    ok('approved: the request document is copied to the party', l_n = 1);
    select count(*) into l_n from xxfnd_attached_documents_v
     where entity_name = 'XXCMP_REQUESTS' and pk1_value = to_char(l_a) and title = 'R111 approved ' || l_tag;
    ok('approved: the request keeps its own document', l_n = 1);
    select count(*) into l_n from xxfnd_attached_documents_v
     where entity_name = 'XXCMP_PARTIES' and title = 'R111 rejected ' || l_tag;
    ok('rejected: the request document is not copied to the party', l_n = 0);
    xxfnd_vpd_pkg.end_trusted;

    -- KYC not required closes the request
    xxcmp_request_pkg.close_without_case(l_b);
    ok('KYC not required = KYC Not Required', status(l_b) = 'NOT_REQUIRED');
    ok('the not-required message', xxcmp_request_pkg.submit_message(l_b) = 'KYC is not needed. Kindly proceed.');
    ok('the required message names the counterparty (KYC 121)', xxcmp_request_pkg.submit_message(l_a)
       like 'The KYC request for % has been submitted for the Risk Management Division review');
    ok('status tones', xxcmp_request_pkg.status_tone('UNDER_REVIEW') = 'info' and xxcmp_request_pkg.status_tone('NOT_REQUIRED') = 'exempt');   -- KYC 110: purple

    -- KYC 107 (I-004, G2): the requester can cancel a request after it is submitted, until it is decided
    ok('an approved request cannot be cancelled', xxcmp_request_pkg.cancel_error(l_a) like '%is closed%');
    xxcmp_request_pkg.save_request(l_c, 'NEW', null, 'ORGANIZATION', 'R107 ' || l_tag, 'AE', 'CR7-' || l_tag,
                                   'PRIVATE_COMPANY', null, null, null, null, null, null, null, p_draft => 'Y',
                                   p_registration_type => 'COMMERCIAL_REGISTRATION', p_requesting_country => 'QA');
    xxcmp_request_pkg.case_changed(l_c, 'INVESTIGATION');
    ok('under review: the requester can cancel', xxcmp_request_pkg.cancel_error(l_c) is null);
    xxcmp_request_pkg.case_changed(l_c, 'PENDING_APPROVAL');
    ok('in approval: the requester can cancel', xxcmp_request_pkg.cancel_error(l_c) is null);
    xxcmp_request_pkg.cancel(l_c, 'Not needed any more');
    ok('cancelled after submit: status Cancelled', status(l_c) = 'CANCELLED');
    ok('a cancelled request cannot be cancelled again', xxcmp_request_pkg.cancel_error(l_c) like '%is closed%');

    -- Assign is refused for a task that is not the request's checklist task
    begin
        xxcmp_request_pkg.assign_request(l_a, -1, 'REQ1');
        ok('assign with a foreign task is refused', false);
    exception
        when others then
            ok('assign with a foreign task is refused: ' || sqlerrm, true);
    end;
    ok('bulk assign without tasks assigns nothing', xxcmp_request_pkg.assign_requests(l_a || ':' || l_b, 'REQ1') = 0);
    -- KYC 110 (I-122, #313): the kind of information Compliance asks for is one of three and is kept on the request
    begin
        xxcmp_request_pkg.set_info_request_type(l_a, 'OTHER');
        ok('an information request type outside the three is refused', false);
    exception
        when others then
            ok('an information request type outside the three is refused: ' || sqlcode, sqlcode = -20720);
    end;
    xxcmp_request_pkg.set_info_request_type(l_a, 'DOCUMENTS');
    select info_request_type into l_st from xxcmp_requests where request_id = l_a;
    ok('the information request type is kept on the request', l_st = 'DOCUMENTS');
    ok('its action reads as the lookup meaning',
       xxfnd_lookup_pkg.lookup_meaning('KYC_INFO_REQUEST_TYPE', l_st) = 'Add / Update Documents');   -- KYC 123 (#433): was Additional Documents Requested

    rollback;
    apex_session.delete_session;
exception
    when others then
        rollback;
        dbms_output.put_line('FAIL ' || sqlerrm);

end;
/
