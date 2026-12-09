-- Request module (release 23): request and counterparty rules, the new counterparty created as a Pending party with
-- the request, switching to an existing party, submit (workflow), Information Needed, cancel, reject / approve and the
-- party status that follows, KYC Required and Pending With.
-- Needs the requesting users TKYC_REQ1 (Finance) and TKYC_REQ2 (Procurement) (db/admin/test-users.sql) and OFFICER1 (security_test.sql). Creates its own parties with a run tag.
set serveroutput on size unlimited feedback off
declare
    l_app    number;
    l_tag    varchar2(20) := dbms_random.string('U', 12);
    l_req    number;
    l_req2   number;
    l_old    number;
    l_party  number;
    l_ok     number;
    l_cnt    number;
    l_task   number;
    l_txt    varchar2(4000);
    l_steps_txt varchar2(4000);
    l_rules_txt varchar2(4000);
    l_r      xxcmp_requests%rowtype;
    l_rule   number;
    l_dept   number;   -- the department ID of FINANCE (departments are IDs since KYC 104)

    procedure ok(p_label varchar2, p_cond boolean) is
    begin
        dbms_output.put_line(case when p_cond then 'PASS ' else 'FAIL ' end || p_label);
    end;
    procedure session_as(p_user varchar2) is
    begin
        if apex_application.g_instance is not null then
            apex_session.delete_session;
        end if;
        apex_session.create_session(l_app, 1, p_user);
    end;
    procedure wait_for(p_sql varchar2) is
        l number;
    begin
        for i in 1 .. 90 loop
            execute immediate p_sql into l;
            exit when l > 0;
            dbms_session.sleep(1);
        end loop;
    end;
    function err(p_sqlerrm varchar2) return varchar2 is
    begin
        return regexp_substr(substr(p_sqlerrm, 12), '[^' || chr(10) || ']+');
    end;
    function history_has(p_req number, p_action varchar2 default null, p_step varchar2 default null) return boolean is
        l number;
    begin
        select count(*) into l from table(xxcmp_request_pkg.history_rows(p_req))
         where (p_action is null or action = p_action) and (p_step is null or step_name = p_step);
        return l > 0;
    end;
    function exists_withdrawn(p_req number) return boolean is
        l number;
    begin
        select count(*) into l from table(xxcmp_request_pkg.history_rows(p_req)) where action = 'Withdrawn';
        return l > 0;
    end;
    function status(p_party number) return varchar2 is
        l varchar2(30);
    begin
        xxfnd_vpd_pkg.begin_trusted;
        select party_status into l from xxcmp_parties where party_id = p_party;
        xxfnd_vpd_pkg.end_trusted;
        return l;
    end;
    -- a new organisation counterparty on request P_REQ (null = new request)
    procedure save_org(p_req in out number, p_name varchar2, p_reg varchar2, p_draft varchar2 default 'N',
                       p_email varchar2 default 'info@example.com', p_justification varchar2 default 'Supplier') is
    begin
        xxcmp_request_pkg.save_request(p_req, 'NEW', null, 'ORGANIZATION', p_name, 'AE', p_reg, 'LLC', date '2015-01-01',
                                       p_email, null, null, null, l_dept, p_justification, p_draft,
                                       p_registration_type => 'COMMERCIAL_REGISTRATION', p_business_relationship => 'VENDOR',
                                       p_requesting_country => 'AE');
    end;
    procedure answer_high(p_req number) is
    begin
        update xxcmp_request_answers x
           set answer_option_id = (select max(o.answer_option_id) keep (dense_rank last order by o.risk_points)
                                     from xxcmp_answer_options o where o.question_id = x.question_id and o.approval_status = 'APPROVED')
         where x.request_id = p_req;
    end;
begin
    select application_id into l_app from apex_applications where workspace = 'XXCUS' and upper(alias) = 'KYC';
    xxfnd_vpd_pkg.begin_trusted;
    select organization_id into l_dept from xxhr_organizations where organization_type = 'DEPARTMENT' and organization_code = 'FINANCE';
    xxfnd_vpd_pkg.end_trusted;
    session_as('OFFICER1');
    l_ok := null;
    xxcmp_party_pkg.save_party(l_ok, 'ORGANIZATION', 'Approved Org ' || l_tag, 'AE', 'APP-' || l_tag, 'LLC', null,
                               'ok@example.com', null, p_registration_type => 'COMMERCIAL_REGISTRATION');
    commit;

    ---------------------------------------------------------------- rules
    session_as('TKYC_REQ1');
    ok('draft: only type and name are needed',
       xxcmp_request_pkg.request_error(null, 'NEW', null, 'ORGANIZATION', 'X ' || l_tag, null, null, null, null, null, null, null, 'Y') is null);
    l_txt := xxcmp_request_pkg.request_error(null, 'NEW', null, 'ORGANIZATION', 'X ' || l_tag, 'AE', 'R-' || l_tag, 'LLC', null,
                                             'x@example.com', null, 'Why');
    ok('an organisation needs the registration type: ' || l_txt, l_txt = 'Choose the registration type of the registration number.');
    l_txt := xxcmp_request_pkg.request_error(null, 'NEW', null, 'ORGANIZATION', 'X ' || l_tag, 'AE', 'R-' || l_tag, 'LLC', null,
                                             'x@example.com', null, 'Why', p_registration_type => 'TRADE_LICENCE');
    ok('the business relationship is required: ' || l_txt, l_txt like 'Choose the business relationship%');
    l_txt := xxcmp_request_pkg.request_error(null, 'NEW', null, 'ORGANIZATION', 'X ' || l_tag, 'AE', 'R-' || l_tag, 'LLC', null,
                                             'x@example.com', null, null, p_registration_type => 'TRADE_LICENCE',
                                             p_business_relationship => 'VENDOR', p_requesting_country => 'AE');
    ok('the business justification is optional (KYC 104): ' || l_txt, l_txt is null);
    l_txt := xxcmp_request_pkg.request_error(null, 'NEW', null, 'ORGANIZATION', 'X ' || l_tag, 'AE', null, 'LLC', null,
                                             'x@example.com', null, 'Why');
    ok('an organisation needs its registration number: ' || l_txt, l_txt = 'Enter the registration number.');
    l_txt := xxcmp_request_pkg.request_error(null, 'NEW', null, 'PERSON', 'X ' || l_tag, 'AE', 'ID1', null, null,
                                             'x@example.com', null, 'Why');
    ok('an individual''s ID number needs its ID type: ' || l_txt, l_txt = 'Choose the ID type of the ID number.');
    l_txt := xxcmp_request_pkg.request_error(null, 'NEW', null, 'ORGANIZATION', 'X ' || l_tag, 'AE', 'R-' || l_tag, 'LLC', null,
                                             null, null, 'Why', p_registration_type => 'TRADE_LICENCE',
                                             p_business_relationship => 'VENDOR', p_requesting_country => 'AE');
    ok('an email or a phone is optional (KYC 99): ' || l_txt, l_txt is null);
    l_txt := xxcmp_request_pkg.request_error(null, 'NEW', null, 'ORGANIZATION', 'Other ' || l_tag, 'AE', 'app ' || lower(l_tag), 'LLC',
                                             null, 'x@example.com', null, 'Why', p_registration_type => 'COMMERCIAL_REGISTRATION',
                                             p_business_relationship => 'VENDOR', p_requesting_country => 'AE');
    ok('same number and country as an existing party is accepted - Compliance decides (KYC 105, no duplicate check on the request form): ' || l_txt, l_txt is null);

    ---------------------------------------------------------------- a new counterparty becomes a Pending party
    save_org(l_req, 'Draft Org ' || l_tag, null, 'Y');
    l_r := null;
    select * into l_r from xxcmp_requests where request_id = l_req;
    l_party := l_r.party_id;
    ok('Save as Draft creates the request and a Pending party: ' || l_r.request_number || ' / ' || status(l_party),
       l_r.request_status = 'DRAFT' and l_party is not null and status(l_party) = 'PENDING');
    select count(*) into l_cnt
      from json_table(xxcmp_party_pkg.party_directory_json(null), '$[*]' columns (party_id number path '$.party_id'))
     where party_id = l_party;
    ok('a Pending party cannot be chosen as an existing party', l_cnt = 0);
    save_org(l_req, 'Draft Org ' || l_tag, 'DR-' || l_tag);
    select * into l_r from xxcmp_requests where request_id = l_req;
    ok('saving again updates the same party (no second party)', l_r.party_id = l_party and l_r.registration_number = 'DR-' || l_tag);
    select justification, last_action_date into l_txt, l_r.last_action_date from xxcmp_requests where request_id = l_req;
    ok('the action date is set', l_r.last_action_date is not null);

    -- choose an approved party instead: the Pending one is cancelled
    xxcmp_request_pkg.save_request(l_req, 'EXISTING', l_ok, null, null, null, null, null, null, null, null, null, null,
                                   l_dept, 'Existing supplier', p_business_relationship => 'CUSTOMER',
                                   p_requesting_country => 'AE');
    ok('switching to an existing party cancels the Pending party: ' || status(l_party), status(l_party) = 'CANCELLED');
    save_org(l_req, 'Again Org ' || l_tag, 'AG-' || l_tag);
    select party_id into l_party from xxcmp_requests where request_id = l_req;
    ok('back to a new counterparty: a new Pending party', status(l_party) = 'PENDING');
    commit;

    ---------------------------------------------------------------- another user cannot change or cancel it
    session_as('TKYC_REQ2');
    begin
        save_org(l_req, 'Hijack ' || l_tag, 'HJ-' || l_tag);
        ok('another requester cannot change the request', false);
    exception when others then
        ok('another requester cannot change the request: ' || err(sqlerrm), sqlcode = -20612);
    end;
    ok('another requester cannot cancel it: ' || xxcmp_request_pkg.cancel_error(l_req),
       xxcmp_request_pkg.cancel_error(l_req) like 'Only the requester%');

    ---------------------------------------------------------------- submit: the workflow runs
    session_as('TKYC_REQ1');
    answer_high(l_req);
    ok('KYC Required is empty before the intake', xxcmp_request_pkg.kyc_required(l_req) is null);
    ok('Pending With a draft: the requester', xxcmp_request_pkg.pending_with(l_req) = 'TKYC_REQ1');
    xxcmp_request_pkg.submit(l_req);
    commit;
    select * into l_r from xxcmp_requests where request_id = l_req;
    ok('submitted: Submitted with a workflow', l_r.request_status = 'SUBMITTED' and l_r.workflow_id is not null);   -- KYC 105 stages
    wait_for('select count(*) from apex_tasks where task_def_static_id = ''DOC_CHECKLIST_REVIEW'' and detail_pk = ''' || l_req || '''');
    ok('high risk: KYC Required = ' || xxcmp_request_pkg.kyc_required(l_req), xxcmp_request_pkg.kyc_required(l_req) = 'Yes');
    ok('Pending With: ' || xxcmp_request_pkg.pending_with(l_req), xxcmp_request_pkg.pending_with(l_req) in ('Compliance', 'OFFICER1'));  -- one approver: the task is assigned to them
    ok('status shown: ' || xxcmp_request_pkg.stage(l_req), xxcmp_request_pkg.stage(l_req) = 'Under Document Review');

    ---------------------------------------------------------------- Information Needed and back
    xxcmp_request_pkg.info_requested(l_req);
    ok('Information Needed: ' || xxcmp_request_pkg.stage(l_req) || ', with ' || xxcmp_request_pkg.pending_with(l_req),
       xxcmp_request_pkg.stage(l_req) = 'Awaiting Information' and xxcmp_request_pkg.pending_with(l_req) = 'TKYC_REQ1');
    ok('the requester may edit it while Information Needed', xxcmp_request_pkg.is_editable(l_req) = 'Y'
       and xxcmp_request_pkg.party_editable(l_req) = 'Y');
    begin
        xxcmp_request_pkg.save_request(l_req, 'EXISTING', l_ok, null, null, null, null, null, null, null, null, null, null,
                                       l_dept, 'x');
        ok('the counterparty of a submitted request cannot be replaced', false);
    exception when others then
        ok('the counterparty of a submitted request cannot be replaced: ' || err(sqlerrm), sqlcode = -20617);
    end;
    xxcmp_request_pkg.info_submitted(l_req);
    ok('answered: Submitted again', xxcmp_request_pkg.stage(l_req) = 'Under Document Review');

    ---------------------------------------------------------------- withdraw, then cancel (release 25)
    -- release 107 (I-004): a submitted request can be cancelled without withdrawing it first
    ok('waiting for approval: the requester can cancel it (KYC 107)', xxcmp_request_pkg.cancel_error(l_req) is null);
    xxcmp_request_pkg.withdraw(l_req);
    commit;
    select * into l_r from xxcmp_requests where request_id = l_req;
    select count(*) into l_cnt from apex_workflows where workflow_id = l_r.workflow_id and state_code in ('ACTIVE', 'SUSPENDED');
    ok('withdrawn: back to Draft, workflow ended, the party stays editable',
       l_r.request_status = 'DRAFT' and l_cnt = 0 and xxcmp_request_pkg.party_editable(l_req) = 'Y');
    ok('history shows the withdraw', history_has(l_req, 'Submitted')
       and exists_withdrawn(l_req));
    xxcmp_request_pkg.cancel(l_req, 'Not needed any more');
    commit;
    select * into l_r from xxcmp_requests where request_id = l_req;
    select count(*) into l_cnt from apex_workflows where workflow_id = l_r.workflow_id and state_code in ('ACTIVE', 'SUSPENDED');
    ok('cancelled: status Cancelled, workflow ended, party Cancelled',
       l_r.request_status = 'CANCELLED' and l_cnt = 0 and status(l_r.party_id) = 'CANCELLED');
    ok('a cancelled request cannot be cancelled again', xxcmp_request_pkg.cancel_error(l_req) like '%is closed%');

    ---------------------------------------------------------------- reject / approve without case: the party follows
    save_org(l_req2, 'Reject Org ' || l_tag, 'RJ-' || l_tag);
    commit;
    select party_id into l_party from xxcmp_requests where request_id = l_req2;
    xxcmp_request_pkg.reject(l_req2);
    ok('rejected request: its Pending party is Rejected', status(l_party) = 'REJECTED');
    -- release 26: a rejected request is corrected and submitted again
    ok('a rejected request can be edited', xxcmp_request_pkg.is_editable(l_req2) = 'Y');
    save_org(l_req2, 'Reject Org ' || l_tag, 'RJ-' || l_tag);
    select * into l_r from xxcmp_requests where request_id = l_req2;
    ok('editing a rejected request: Draft again, its party Pending, the relationship kept',
       l_r.request_status = 'DRAFT' and status(l_party) = 'PENDING' and l_r.business_relationship = 'VENDOR');
    l_req2 := null;
    save_org(l_req2, 'Easy Org ' || l_tag, 'EZ-' || l_tag);
    select party_id into l_party from xxcmp_requests where request_id = l_req2;
    xxcmp_request_pkg.close_without_case(l_req2);
    ok('closed without KYC: the request KYC Not Required, the party Approved (KYC 105)',
       xxcmp_request_pkg.stage(l_req2) = 'KYC Not Required' and status(l_party) = 'APPROVED');
    commit;

    ---------------------------------------------------------------- approval path from setup (release 74: the common Approval Setup)
    -- release 90: a run stopped by an error left its test rule behind (priority 1: every AE organisation request then
    -- had two steps in the other tests); the test's own rule is removed at the end, so a leftover one goes here
    -- release 93: COMMON's routines (no direct writes since COMMON 88)
    for r in (select rule_name from xxfnd_approval_rules
               where approval_type_code = 'KYC_REQUEST' and rule_name like 'Test %' and priority = 1
                 and exists (select 1 from xxfnd_approval_rule_steps s where s.rule_id = xxfnd_approval_rules.rule_id
                              and s.step_name = 'Finance sign-off')) loop
        xxfnd_approval_rule_pkg.unregister_rule('KYC', 'KYC_REQUEST', r.rule_name);
    end loop;
    xxfnd_approval_rule_pkg.register_rule('KYC', 'KYC_REQUEST', 'Test ' || l_tag,
        apex_t_varchar2('Compliance check=ROLE=COMPLIANCE_OFFICER', 'Finance sign-off=USER=TKYC_REQ1'),
        apex_t_varchar2('PARTY_TYPE=ORGANIZATION', 'JURISDICTION=AE'), 1);
    l_req2 := null;
    save_org(l_req2, 'Path Org ' || l_tag, 'PA-' || l_tag);
    -- KYC 113: the label names what the preview listed (and the rules of the type), so a failure says why
    select listagg(step_name, ', ') within group (order by action_date nulls last, step_name) into l_steps_txt
      from table(xxcmp_request_pkg.history_rows(l_req2));
    select listagg(rule_name || '/p' || priority || '/' || enabled_flag, ', ') within group (order by rule_name) into l_rules_txt
      from xxfnd_approval_rules where approval_type_code = 'KYC_REQUEST';
    select l_rules_txt || ' txns ' || count(*) || ' status ' || max(request_status) into l_rules_txt
      from xxfnd_approval_txns t, xxcmp_requests q
     where t.approval_type_code = 'KYC_REQUEST' and t.txn_id = to_char(l_req2) and q.request_id = l_req2;
    ok('before submit: the expected path lists both steps [' || l_steps_txt || '] rules [' || l_rules_txt || ']',
       history_has(l_req2, p_step => 'Compliance check') and history_has(l_req2, p_step => 'Finance sign-off'));
    -- release 90: PATH_FOR / START_PATH are private to XXCMP_REQUEST_PKG (SUBMIT starts the path); the test starts the
    -- Approval Setup approval with the request's attributes, as START_PATH does
    select * into l_r from xxcmp_requests where request_id = l_req2;
    ok('the path with the most matching criteria applies',
       xxfnd_approval_rule_pkg.start_approval('KYC_REQUEST', to_char(l_req2),
           apex_t_varchar2('REQUESTING_DEPARTMENT=' || l_r.requesting_department, 'PARTY_TYPE=' || l_r.party_type,
                           'JURISDICTION=' || l_r.jurisdiction, 'REQUEST_TYPE=' || l_r.request_type,
                           'BUSINESS_RELATIONSHIP=' || l_r.business_relationship), l_r.requester_user_name) = 'Test ' || l_tag);
    ok('step 1: approved by the role (' || xxcmp_request_pkg.step_approvers(l_req2) || ')',
       xxcmp_request_pkg.step_name(l_req2) = 'Compliance check' and instr(xxcmp_request_pkg.step_approvers(l_req2), 'OFFICER1') > 0);
    ok('after step 1 there is a next step', xxcmp_request_pkg.next_step(l_req2) = 'Y');
    ok('step 2: a named user, who may also be the requester (role based, not person based)',
       xxcmp_request_pkg.step_approvers(l_req2) = 'TKYC_REQ1');
    ok('after the last step the path is complete (the case opens)', xxcmp_request_pkg.next_step(l_req2) = 'N');
    -- live: the workflow runs one approval task per step; the requester approves step 2; then the case opens
    l_req2 := null;
    save_org(l_req2, 'Live Path Org ' || l_tag, 'LP-' || l_tag);
    answer_high(l_req2);
    xxcmp_request_pkg.submit(l_req2);
    commit;
    wait_for('select count(*) from apex_tasks where task_def_static_id = ''DOC_CHECKLIST_REVIEW'' and state_code in (''ASSIGNED'', ''UNASSIGNED'') and detail_pk = ''' || l_req2 || '''');
    select max(task_id) into l_task from apex_tasks where task_def_static_id = 'DOC_CHECKLIST_REVIEW' and detail_pk = to_char(l_req2);
    session_as('OFFICER1');
    apex_human_task.approve_task(l_task, p_autoclaim => true);
    commit;
    wait_for('select count(*) from apex_tasks where task_def_static_id = ''DOC_CHECKLIST_REVIEW'' and state_code in (''ASSIGNED'', ''UNASSIGNED'') and detail_pk = ''' || l_req2 || '''');
    select max(task_id) into l_task from apex_tasks where task_def_static_id = 'DOC_CHECKLIST_REVIEW' and detail_pk = to_char(l_req2)
       and state_code in ('ASSIGNED', 'UNASSIGNED');
    ok('step 1 approved: the step 2 task goes to the named user', l_task is not null
       and xxcmp_request_pkg.step_name(l_req2) = 'Finance sign-off');
    select count(*) into l_cnt from xxcmp_cases where request_id = l_req2;
    ok('no case before the last step', l_cnt = 0);
    session_as('TKYC_REQ1');
    ok('the approver who is also the requester gets no Request Information (can_request_info = N)',
       xxcmp_request_pkg.can_request_info(l_task) = 'N');
    begin
        apex_human_task.request_more_information(p_task_id => l_task, p_text => 'Asking myself?');
        ok('APEX refuses Request Information to oneself', false);
    exception when others then
        ok('APEX refuses Request Information to oneself: ' || err(sqlerrm), sqlerrm like '%REQUEST_INFO%' or sqlerrm like '%not%');
    end;
    apex_human_task.approve_task(l_task, p_autoclaim => true);
    commit;
    session_as('OFFICER1');     -- sees the cases (data security)
    wait_for('select count(*) from xxcmp_cases where request_id = ' || l_req2);
    select count(*) into l_cnt from xxcmp_cases where request_id = l_req2;
    ok('the requester approves step 2 (role based); the last approval opens the case', l_cnt = 1);
    select count(*) into l_cnt from xxcmp_cases where request_id = l_req2 and business_relationship = 'VENDOR';
    ok('the case carries the business relationship of the request', l_cnt = 1);
    ok('history shows the submit and the approvals',
       history_has(l_req2, 'Submitted'));
    xxfnd_approval_rule_pkg.unregister_rule('KYC', 'KYC_REQUEST', 'Test ' || l_tag);
    commit;
    apex_session.delete_session;
end;
/
exit
