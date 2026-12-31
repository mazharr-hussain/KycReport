--------------------------------------------------------------------------------
-- XXCMP_TEST_DATA_PKG body (see the specification).
--------------------------------------------------------------------------------
create or replace package body xxcmp_test_data_pkg as

    c_wait_seconds constant pls_integer := 120;
    g_app    number;
    g_tag    varchar2(20);
    g_seq    pls_integer := 0;
    g_req1    varchar2(255);   -- requester
    g_req2    varchar2(255);   -- a second requester (other department when possible)
    g_officer varchar2(255);   -- Compliance Officer
    g_mgr     varchar2(255);   -- Compliance Manager (approval level 1)
    g_head    varchar2(255);   -- Head of Compliance (approval level 2)

    ----------------------------------------------------------------------------- helpers
    procedure say(p_text in varchar2) is
    begin
        xxfnd_util_pkg.log(p_text);
    end say;

    procedure session_as(p_user in varchar2) is
    begin
        if apex_application.g_instance is not null then
            apex_session.delete_session;
        end if;
        apex_session.create_session(g_app, 1, p_user);
    end session_as;

    procedure end_session is
    begin
        if apex_application.g_instance is not null then
            apex_session.delete_session;
        end if;
    exception when others then
        -- the sample data goes on; the run log shows that the session could not be ended (release 118, #381)
        xxfnd_util_pkg.log('session not ended: ' || substr(sqlerrm, 1, 200));
    end end_session;

    function dept(p_code in varchar2) return number is
        l number;
    begin
        select min(organization_id) into l from xxhr_organizations
         where organization_type = 'DEPARTMENT' and organization_code = p_code;
        return l;
    end dept;

    -- APEX runs workflow activities in a background job after the commit: wait until p_sql counts > 0
    procedure wait_for(p_what in varchar2, p_sql in varchar2) is
        l number;
    begin
        for i in 1 .. c_wait_seconds loop
            execute immediate p_sql into l;
            exit when l > 0;
            dbms_session.sleep(1);
        end loop;
        if l = 0 then
            xxfnd_error_pkg.raise_error('XXCMP_TEST_TIMEOUT', apex_t_varchar2(p_what));
        end if;
    end wait_for;

    function open_task(p_def in varchar2, p_pk in varchar2) return number is
        l number;
    begin
        select max(task_id) into l from apex_tasks
         where task_def_static_id = p_def and detail_pk = p_pk and state_code in ('UNASSIGNED', 'ASSIGNED');
        return l;
    end open_task;

    function next_name(p_base in varchar2) return varchar2 is
    begin
        g_seq := g_seq + 1;
        return p_base || ' ' || g_tag || '-' || g_seq;
    end next_name;

    -- a new counterparty (organisation) request of the signed-in requester, as a draft or ready to submit
    function new_request(p_name in varchar2, p_dept in varchar2 default 'PROCUREMENT', p_draft in varchar2 default 'N')
        return number is
        l number;
    begin
        begin
            xxcmp_request_pkg.save_request(l, 'NEW', null, 'ORGANIZATION', p_name, 'AE',
                       upper(replace(substr(p_name, 1, 12), ' ')) || to_char(systimestamp, 'HH24MISSFF3'), 'LLC', null,
                       'contact@example.com', '+971 4 000 0000', null, null, dept(p_dept), 'Sample request: ' || p_name,
                       p_draft => p_draft, p_registration_type => 'COMMERCIAL_REGISTRATION',
                       p_business_relationship => 'VENDOR', p_requesting_country => 'AE');
        end;
        return l;
    end new_request;

    procedure answer(p_req in number, p_q in varchar2, p_label in varchar2) is
    begin
        update xxcmp_request_answers a
           set answer_option_id = (select o.answer_option_id from xxcmp_answer_options o
                                    where o.question_id = a.question_id and o.answer_label = p_label)
         where a.request_id = p_req and a.respondent_type = 'REQUESTER'
           and a.question_id = (select q.question_id from xxcmp_questions q
                                 join xxcmp_requests r on r.questionnaire_code = q.questionnaire_code
                                where r.request_id = p_req and q.question_text like '%' || p_q || '%');
    end answer;

    -- the five questions: total 12 = KYC required, goes to Compliance
    procedure answer_high(p_req in number) is
    begin
        answer(p_req, 'Country Where Contract will be Provided', 'Outside Qatar');
        answer(p_req, 'Ownership Structure', 'Non-Qatari / Foreign-Owned Legal Entity');
        answer(p_req, 'Business Relationship Type', 'Goods Suppliers / Contractors');
        answer(p_req, 'Financial Exposure', 'Above QAR 10,000,000');
        answer(p_req, 'related-party', 'No');
    end answer_high;

    -- total 3 = KYC not required
    procedure answer_low(p_req in number) is
    begin
        answer(p_req, 'Country Where Contract will be Provided', 'Qatar');
        answer(p_req, 'Ownership Structure', 'Qatari Fully-Owned Legal Entity');
        answer(p_req, 'Business Relationship Type', 'QD Customers for Commodities and/or Services');
        answer(p_req, 'Financial Exposure', 'Below QAR 50,000');
        answer(p_req, 'related-party', 'No');
    end answer_low;

    -- total 7 = the exempt line (8 would need KYC)
    procedure answer_seven(p_req in number) is
    begin
        answer(p_req, 'Country Where Contract will be Provided', 'Outside Qatar');
        answer(p_req, 'Ownership Structure', 'Non-Qatari / Foreign-Owned Legal Entity');
        answer(p_req, 'Business Relationship Type', 'QD Customers for Commodities and/or Services');
        answer(p_req, 'Financial Exposure', 'Below QAR 50,000');
        answer(p_req, 'related-party', 'No');
    end answer_seven;

    -- REQ1 submits a KYC-required request; waits for the checklist task of Compliance. Returns the request id.
    function submitted_request(p_base in varchar2) return number is
        l_req number;
    begin
        session_as(g_req1);
        l_req := new_request(next_name(p_base));
        answer_high(l_req);
        xxcmp_request_pkg.submit(l_req);
        commit;
        wait_for('the checklist task of request ' || l_req,
                 'select count(*) from apex_tasks where task_def_static_id = ''DOC_CHECKLIST_REVIEW'' and detail_pk = '''
                 || l_req || ''' and state_code in (''ASSIGNED'', ''UNASSIGNED'')');
        return l_req;
    end submitted_request;

    -- OFFICER1 approves the checklist: the case opens (Under Review). Returns the case id.
    function open_case(p_req in number) return number is
        l_task number;
        l_case number;
    begin
        l_task := open_task('DOC_CHECKLIST_REVIEW', to_char(p_req));
        session_as(g_officer);
        apex_human_task.approve_task(l_task, p_autoclaim => true);
        commit;
        wait_for('the case of request ' || p_req,
                 'select count(*) from apex_tasks t join xxcmp_cases c on to_char(c.case_id) = t.detail_pk '
                 || 'where t.task_def_static_id = ''CASE_INVESTIGATION'' and c.request_id = ' || p_req);
        select max(case_id) into l_case from xxcmp_cases where request_id = p_req;
        return l_case;
    end open_case;

    -- the officer's work and Submit for approval: the case waits for level 1 (Pending approval)
    procedure submit_case(p_case in number, p_party in number) is
    begin
        session_as(g_officer);
        update xxcmp_cases set risk_tier = 'HIGH', assigned_to = g_officer,
                               report_conclusion = 'Sample data: the counterparty was reviewed.', next_steps = 'Annual review.'
         where case_id = p_case;
        insert into xxcmp_screenings (case_id, party_id, screening_type, match_status, pep_flag)
        values (p_case, p_party, 'PEP', 'POTENTIAL_MATCH', 'Y');
        xxcmp_case_pkg.apply_screening(p_case);
        update xxcmp_request_answers set answer_text = 'Trading profits'
         where case_id = p_case and respondent_type = 'OFFICER';
        xxcmp_case_pkg.submit_for_approval(p_case);
        commit;
        wait_for('the approval task of case ' || p_case,
                 'select count(*) from apex_tasks where task_def_static_id = ''CASE_APPROVAL'' and detail_pk = ''' || p_case || '''');
    end submit_case;

    ----------------------------------------------------------------------------- scenarios
    procedure sc_draft is
        l number;
    begin
        session_as(g_req1);
        l := new_request(next_name('Sample Draft Trading'), 'PROCUREMENT', 'Y');
        say('DRAFT: request ' || l || ' saved as a draft (no answers yet)');
        session_as(g_req2);
        l := new_request(next_name('Sample Draft Supplies'), 'PROCUREMENT', 'Y');
        answer_high(l);
        say('DRAFT: request ' || l || ' saved as a draft with its five answers');
        commit;
    end sc_draft;

    procedure sc_not_required is
        l number;
    begin
        session_as(g_req1);
        l := new_request(next_name('Sample Low Risk Co'));
        answer_low(l);
        xxcmp_request_pkg.submit(l);
        commit;
        wait_for('request ' || l || ' closed as KYC Not Required',
                 'select count(*) from xxcmp_requests where request_id = ' || l || ' and request_status = ''NOT_REQUIRED''');
        say('NOT_REQUIRED: request ' || l || ' (score 3) closed as KYC Not Required');
    end sc_not_required;

    procedure sc_exempt_line is
        l number;
    begin
        session_as(g_req1);
        l := new_request(next_name('Sample Exempt Line Co'));
        answer_seven(l);
        xxcmp_request_pkg.submit(l);
        commit;
        wait_for('request ' || l || ' closed as KYC Not Required',
                 'select count(*) from xxcmp_requests where request_id = ' || l || ' and request_status = ''NOT_REQUIRED''');
        say('EXEMPT_LINE: request ' || l || ' (score 7) closed as KYC Not Required');
    end sc_exempt_line;

    procedure sc_submitted is
        l number;
    begin
        l := submitted_request('Sample Waiting Assign');
        say('SUBMITTED: request ' || l || ' submitted, its checklist task waits for Compliance');
    end sc_submitted;

    procedure sc_under_review is
        l_req number;
        l_case number;
    begin
        l_req := submitted_request('Sample Under Review');
        l_case := open_case(l_req);
        say('UNDER_REVIEW: request ' || l_req || ', case ' || l_case || ' under investigation by ' || g_officer);
    end sc_under_review;

    -- the checklist task: Compliance asks the requester for P_TYPE (DOCUMENTS / CLARIFICATION / UPDATE)
    procedure info_request(p_base in varchar2, p_type in varchar2, p_text in varchar2) is
        l_req  number;
        l_task number;
    begin
        l_req := submitted_request(p_base);
        l_task := open_task('DOC_CHECKLIST_REVIEW', to_char(l_req));
        session_as(g_officer);
        for t in (select 1 from apex_tasks where task_id = l_task and state_code = 'UNASSIGNED') loop
            apex_human_task.claim_task(p_task_id => l_task);
        end loop;
        xxcmp_request_pkg.set_info_request_type(l_req, p_type);
        apex_human_task.request_more_information(p_task_id => l_task, p_text => p_text);
        commit;
        wait_for('request ' || l_req || ' Awaiting Information',
                 'select count(*) from xxcmp_requests where request_id = ' || l_req || ' and request_status = ''INFO_NEEDED''');
        say('INFO_' || p_type || ': request ' || l_req || ' is Awaiting Information (' || p_type || ')');
    end info_request;

    procedure sc_info_documents is
    begin
        info_request('Sample Needs Documents', 'DOCUMENTS', 'Please attach the trade licence and the certificate of incorporation.');
    end sc_info_documents;

    procedure sc_info_clarification is
    begin
        info_request('Sample Needs Clarification', 'CLARIFICATION', 'Please clarify the ownership structure of the company.');
    end sc_info_clarification;

    procedure sc_info_update is
    begin
        info_request('Sample Needs Update', 'UPDATE', 'Please update the business justification and the contact person.');
    end sc_info_update;

    -- a case under investigation with an information request to the requester (COMMON's RFI)
    procedure sc_case_rfi is
        l_req  number;
        l_case number;
    begin
        l_req := submitted_request('Sample Case RFI');
        l_case := open_case(l_req);
        session_as(g_officer);
        xxfnd_vpd_pkg.begin_trusted;
        xxcmp_case_pkg.raise_rfi('XXCMP_CASES', to_char(l_case), 'REQUESTING_DEPARTMENT', g_req1, null,
                                 'CLARIFICATION', 'Please confirm the trade licence number.', 'N', null);
        xxfnd_vpd_pkg.end_trusted;
        commit;
        say('CASE_RFI: request ' || l_req || ', case ' || l_case || ' has an open information request to ' || g_req1);
    end sc_case_rfi;

    procedure sc_in_approval is
        l_req  number;
        l_case number;
        l_party number;
    begin
        l_req := submitted_request('Sample In Approval');
        l_case := open_case(l_req);
        select party_id into l_party from xxcmp_cases where case_id = l_case;
        submit_case(l_case, l_party);
        say('IN_APPROVAL: request ' || l_req || ', case ' || l_case || ' waits for approval level 1 (managers)');
    end sc_in_approval;

    procedure sc_approved is
        l_req   number;
        l_case  number;
        l_party number;
        l_task  number;
    begin
        l_req := submitted_request('Sample Approved Holdings');
        l_case := open_case(l_req);
        select party_id into l_party from xxcmp_cases where case_id = l_case;
        submit_case(l_case, l_party);
        -- level 1: MGR1
        l_task := open_task('CASE_APPROVAL', to_char(l_case));
        session_as(g_mgr);
        update xxcmp_cases set sar_required_flag = 'N', conditions = 'Annual review' where case_id = l_case;
        apex_human_task.add_task_comment(l_task, 'Level 1 approved (sample data).');
        apex_human_task.approve_task(l_task, p_autoclaim => true);
        commit;
        wait_for('level 2 of case ' || l_case,
                 'select count(*) from apex_tasks where task_def_static_id = ''CASE_APPROVAL'' and detail_pk = ''' || l_case
                 || ''' and state_code in (''UNASSIGNED'', ''ASSIGNED'') and exists (select 1 from apex_task_participants p '
                 || 'where p.task_id = apex_tasks.task_id and p.participant = ''' || g_head || ''')');
        -- level 2: HOC1
        l_task := open_task('CASE_APPROVAL', to_char(l_case));
        session_as(g_head);
        apex_human_task.add_task_comment(l_task, 'Level 2 approved (sample data).');
        apex_human_task.approve_task(l_task, p_autoclaim => true);
        commit;
        wait_for('case ' || l_case || ' closed',
                 'select count(*) from xxcmp_cases where case_id = ' || l_case || ' and closed_date is not null');
        say('APPROVED: request ' || l_req || ', case ' || l_case || ' approved at both levels; the party is Approved');
    end sc_approved;

    procedure sc_rejected is
        l_req   number;
        l_case  number;
        l_party number;
        l_task  number;
    begin
        l_req := submitted_request('Sample Rejected Ltd');
        l_case := open_case(l_req);
        select party_id into l_party from xxcmp_cases where case_id = l_case;
        submit_case(l_case, l_party);
        l_task := open_task('CASE_APPROVAL', to_char(l_case));
        session_as(g_mgr);
        apex_human_task.add_task_comment(l_task, 'Rejected: the ownership could not be verified (sample data).');
        apex_human_task.reject_task(p_task_id => l_task, p_autoclaim => true);
        commit;
        wait_for('case ' || l_case || ' rejected',
                 'select count(*) from xxcmp_cases where case_id = ' || l_case || ' and case_status = ''REJECTED''');
        say('REJECTED: request ' || l_req || ', case ' || l_case || ' rejected by ' || g_mgr);
    end sc_rejected;

    procedure sc_cancelled is
        l number;
    begin
        l := submitted_request('Sample Cancelled Co');
        session_as(g_req1);
        xxcmp_request_pkg.cancel(l, 'No longer needed (sample data)');
        commit;
        say('CANCELLED: request ' || l || ' cancelled by its requester after it was submitted');
    end sc_cancelled;

    ----------------------------------------------------------------------------- main
    procedure run(p_code in varchar2, p_wanted in varchar2) is
    begin
        if upper(p_wanted) <> 'ALL' and instr(',' || replace(upper(p_wanted), ' ') || ',', ',' || p_code || ',') = 0 then
            return;
        end if;
        say('--- ' || p_code);
        begin
            case p_code
                when 'DRAFT'              then sc_draft;
                when 'NOT_REQUIRED'       then sc_not_required;
                when 'EXEMPT_LINE'        then sc_exempt_line;
                when 'SUBMITTED'          then sc_submitted;
                when 'UNDER_REVIEW'       then sc_under_review;
                when 'INFO_DOCUMENTS'     then sc_info_documents;
                when 'INFO_CLARIFICATION' then sc_info_clarification;
                when 'INFO_UPDATE'        then sc_info_update;
                when 'CASE_RFI'           then sc_case_rfi;
                when 'IN_APPROVAL'        then sc_in_approval;
                when 'APPROVED'           then sc_approved;
                when 'REJECTED'           then sc_rejected;
                when 'CANCELLED'          then sc_cancelled;
            end case;
        exception
            when others then
                rollback;
                say(p_code || ' FAILED: ' || sqlerrm);
        end;
        end_session;
    end run;

    procedure create_sample_data(p_confirm in varchar2, p_scenarios in varchar2 default 'ALL',
                                 p_requester in varchar2 default null, p_requester2 in varchar2 default null,
                                 p_officer in varchar2 default null, p_manager in varchar2 default null,
                                 p_head in varchar2 default null) is
        l_missing varchar2(4000);

        -- the user given, else an active user with the role (names starting with TEST first), not already chosen
        function pick(p_given in varchar2, p_role in varchar2, p_not in varchar2 default null) return varchar2 is
            l varchar2(255);
        begin
            if p_given is not null then
                return upper(p_given);
            end if;
            select max(user_name) keep (dense_rank first order by case when user_name like 'TEST%' then 0 else 1 end, user_name)
              into l
              from xxfnd_user_roles_v
             where role_code = p_role and active_flag = 'Y' and user_name <> nvl(p_not, '#')
               and apex_util.get_user_id(user_name) is not null;
            return l;
        end pick;
    begin
        -- the database user ADMIN, or a run authorised by COMMON's Data Tools page (release 114, #341)
        if sys_context('USERENV', 'SESSION_USER') <> 'ADMIN' and xxfnd_data_tool_pkg.authorised_run_yn <> 'Y' then
            xxfnd_error_pkg.raise_error('XXCMP_TEST_ADMIN_ONLY');
        end if;
        if p_confirm is null or p_confirm <> 'CREATE SAMPLE KYC DATA' then
            xxfnd_error_pkg.raise_error('XXCMP_TEST_CONFIRM');
        end if;
        apex_util.set_workspace('XXCUS');
        select max(application_id) into g_app from apex_applications where workspace = 'XXCUS' and upper(alias) = 'KYC';
        if g_app is null then
            xxfnd_error_pkg.raise_error('XXCMP_TEST_NO_APP');
        end if;
        g_req1    := pick(p_requester,  'REQUESTER');
        g_req2    := nvl(pick(p_requester2, 'REQUESTER', g_req1), g_req1);
        g_officer := pick(p_officer,    'COMPLIANCE_OFFICER');
        g_mgr     := pick(p_manager,    'COMPLIANCE_MANAGER');
        g_head    := pick(p_head,       'HEAD_OF_COMPLIANCE');
        if g_req1 is null    then l_missing := l_missing || 'requester (role REQUESTER) '; end if;
        if g_officer is null then l_missing := l_missing || 'officer (role COMPLIANCE_OFFICER) '; end if;
        if g_mgr is null     then l_missing := l_missing || 'manager (role COMPLIANCE_MANAGER) '; end if;
        if g_head is null    then l_missing := l_missing || 'head (role HEAD_OF_COMPLIANCE) '; end if;
        for u in (select column_value usr from table(apex_t_varchar2(g_req1, g_req2, g_officer, g_mgr, g_head))) loop
            if u.usr is not null and apex_util.get_user_id(u.usr) is null then
                l_missing := l_missing || u.usr || ' (no APEX account) ';
            end if;
        end loop;
        if l_missing is not null then
            xxfnd_error_pkg.raise_error('XXCMP_TEST_NO_USERS', apex_t_varchar2(trim(l_missing)));
        end if;
        g_tag := to_char(sysdate, 'DDHH24MI');
        g_seq := 0;
        say('Sample data ' || g_tag || ' (' || p_scenarios || '). Users: requester ' || g_req1 || ', requester 2 ' || g_req2
            || ', officer ' || g_officer || ', manager ' || g_mgr || ', head ' || g_head);
        run('DRAFT', p_scenarios);
        run('NOT_REQUIRED', p_scenarios);
        run('EXEMPT_LINE', p_scenarios);
        run('SUBMITTED', p_scenarios);
        run('UNDER_REVIEW', p_scenarios);
        run('INFO_DOCUMENTS', p_scenarios);
        run('INFO_CLARIFICATION', p_scenarios);
        run('INFO_UPDATE', p_scenarios);
        run('CASE_RFI', p_scenarios);
        run('IN_APPROVAL', p_scenarios);
        run('APPROVED', p_scenarios);
        run('REJECTED', p_scenarios);
        run('CANCELLED', p_scenarios);
        say('--- Done. The requests of this run:');
        for r in (select request_number, party_name, request_status from xxcmp_requests
                   where party_name like '%' || g_tag || '-%' order by request_id) loop
            say(rpad(r.request_number, 12) || rpad(r.request_status, 14) || r.party_name);
        end loop;
    end create_sample_data;

end xxcmp_test_data_pkg;
/
