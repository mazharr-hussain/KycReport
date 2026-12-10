-- Release 149 (I-415): master-data forms - one set of buttons by status, Submit approves at once when approval is off.
-- Run as XXFUSION on a test database; everything is rolled back.
set serveroutput on
declare
    l_pass pls_integer := 0; l_fail pls_integer := 0;
    l_status varchar2(20); l_by varchar2(255); l_flag varchar2(1);
    l_by_in varchar2(255); l_date timestamp; l_new varchar2(20);
    procedure ok(p_label varchar2, p_cond boolean) is
    begin
        if p_cond then l_pass := l_pass + 1; dbms_output.put_line('PASS ' || p_label);
        else l_fail := l_fail + 1; dbms_output.put_line('FAIL ' || p_label); end if;
    end;
    procedure expect_error(p_code in number, p_label in varchar2, p_block in varchar2) is
    begin
        execute immediate p_block;
        ok(p_label || ' (no error)', false);
    exception
        when others then ok(p_label || ' (' || sqlcode || ')', sqlcode = p_code);
    end;
begin
    xxfnd_util_pkg.set_install_mode(true);

    -- the buttons by status
    ok('draft: Save as Draft, Submit, Delete',
       xxfnd_approval_pkg.action_allowed('DRAFT', 'SAVE_DRAFT') = 'Y' and xxfnd_approval_pkg.action_allowed(null, 'SUBMIT') = 'Y'
       and xxfnd_approval_pkg.action_allowed('DRAFT', 'DELETE') = 'Y' and xxfnd_approval_pkg.action_allowed('DRAFT', 'SAVE') = 'N');
    ok('rejected: Save as Draft, Resubmit, Delete (no Submit)',
       xxfnd_approval_pkg.action_allowed('REJECTED', 'SAVE_DRAFT') = 'Y' and xxfnd_approval_pkg.action_allowed('REJECTED', 'RESUBMIT') = 'Y'
       and xxfnd_approval_pkg.action_allowed('REJECTED', 'DELETE') = 'Y' and xxfnd_approval_pkg.action_allowed('REJECTED', 'SUBMIT') = 'N');
    ok('pending approval: no action',
       xxfnd_approval_pkg.action_allowed('PENDING_APPROVAL', 'SAVE') = 'N' and xxfnd_approval_pkg.action_allowed('PENDING_APPROVAL', 'SAVE_DRAFT') = 'N'
       and xxfnd_approval_pkg.action_allowed('PENDING_APPROVAL', 'SUBMIT') = 'N' and xxfnd_approval_pkg.action_allowed('PENDING_APPROVAL', 'DELETE') = 'N');
    ok('approved: Save only (no Delete)',
       xxfnd_approval_pkg.action_allowed('APPROVED', 'SAVE') = 'Y' and xxfnd_approval_pkg.action_allowed('APPROVED', 'DELETE') = 'N'
       and xxfnd_approval_pkg.action_allowed('APPROVED', 'SUBMIT') = 'N');
    expect_error(-20127, 'deleting an approved record is refused', q'~begin xxfnd_approval_pkg.assert_action('APPROVED', 'DELETE'); end;~');
    expect_error(-20127, 'saving a record that waits for approval is refused', q'~begin xxfnd_approval_pkg.assert_action('PENDING_APPROVAL', 'SAVE'); end;~');
    expect_error(-20128, 'a table that is not registered is refused', q'~begin xxfnd_approval_pkg.submit_change('XXFND_NO_SUCH_TABLE', 'X'); end;~');

    -- approval off for the table (the registry flag): Submit approves at once
    select approval_flag into l_flag from xxfnd_config_tables where table_name = 'XXFND_INTEGRATION_PURPOSES';
    update xxfnd_config_tables set approval_flag = 'N' where table_name = 'XXFND_INTEGRATION_PURPOSES';
    insert into xxfnd_integration_purposes (purpose_code, purpose_name, capture_method) values ('R149_OFF', 'R149 test', 'MANUAL');
    select approval_status into l_status from xxfnd_integration_purposes where purpose_code = 'R149_OFF';
    ok('approval off: a new row stays a draft (' || l_status || ')', l_status = 'DRAFT');
    xxfnd_approval_pkg.submit_change('XXFND_INTEGRATION_PURPOSES', 'R149_OFF');
    select approval_status, approved_by into l_status, l_by from xxfnd_integration_purposes where purpose_code = 'R149_OFF';
    ok('approval off: Submit approves at once (' || l_status || ')', l_status = 'APPROVED' and l_by is not null);
    update xxfnd_integration_purposes set purpose_name = 'R149 test 2' where purpose_code = 'R149_OFF';
    select approval_status into l_status from xxfnd_integration_purposes where purpose_code = 'R149_OFF';
    ok('approval off: a change to an approved row stays approved (' || l_status || ')', l_status = 'APPROVED');
    xxfnd_approval_pkg.save_draft('XXFND_INTEGRATION_PURPOSES', 'R149_OFF');
    select approval_status, approved_by into l_status, l_by from xxfnd_integration_purposes where purpose_code = 'R149_OFF';
    ok('Save as Draft puts the row back to draft (' || l_status || ')', l_status = 'DRAFT' and l_by is null);

    -- the rule with a table name: approval off does not hold the row
    l_new := 'APPROVED'; l_by_in := null; l_date := null;
    xxfnd_approval_pkg.apply_rules(false, 'DRAFT', l_new, 'SOMEONE', l_by_in, l_date, 'XXFND_INTEGRATION_PURPOSES');
    ok('apply_rules, approval off: draft -> approved by the submitter', l_new = 'APPROVED' and l_by_in is not null);
    update xxfnd_config_tables set approval_flag = 'Y' where table_name = 'XXFND_INTEGRATION_PURPOSES';
    ok('approval on: the table is under approval again', xxfnd_approval_pkg.is_controlled('XXFND_INTEGRATION_PURPOSES'));

    -- approval off by the application's CONFIG_CHANGE workflow switch (Process Catalogue)
    update xxfnd_workflow_processes set workflow_enabled_flag = 'N'
     where process_code = 'CONFIG_CHANGE'
       and application_code = (select a.application_code from xxfnd_config_tables c join xxfnd_applications a on a.application_id = c.application_id
                                where c.table_name = 'XXFND_INTEGRATION_PURPOSES');
    if sql%rowcount > 0 then
        l_new := 'APPROVED'; l_by_in := null; l_date := null;
        xxfnd_approval_pkg.apply_rules(false, 'DRAFT', l_new, 'SOMEONE', l_by_in, l_date, 'XXFND_INTEGRATION_PURPOSES');
        ok('the application''s approval workflow switched off: approved at once', l_new = 'APPROVED' and l_by_in is not null);
    else
        dbms_output.put_line('SKIP no CONFIG_CHANGE process row for the owner of the table');
    end if;


    -- #423: the categories of the Add Documents dialog follow the roles for the calling page (documents follow the record)
    ok('a page without a registered feature has no role rule',
       xxfnd_attach_pkg.page_access('NO_SUCH_APP', 999999, 'NO_SUCH_USER') = 'Y');
    declare
        l_page number; l_alias varchar2(255); l_shared number; l_seen number;
    begin
        select min(page_id), min(app_alias) into l_page, l_alias from xxfnd_feature_pages where app_alias = 'COMMON';
        ok('a user without a role gets no access to a registered page',
           xxfnd_attach_pkg.page_access(l_alias, l_page, 'NO_SUCH_USER') = 'N');
        select count(*) into l_shared from xxfnd_document_categories_vl c
         where c.enabled_flag = 'Y' and trunc(sysdate) between c.start_date_active and nvl(c.end_date_active, trunc(sysdate))
           and (c.application_code is null or c.application_code = 'COMMON')
           and xxfnd_attach_pkg.category_allowed(l_alias, l_page, c.category_code) = 'Y';
        select count(*) into l_seen from table(xxfnd_attach_pkg.categories_for(l_alias, l_page, 'NO_SUCH_USER'));
        ok('without access only COMMON''s shared categories are offered (' || l_seen || ' of ' || l_shared || ')', l_seen = l_shared);
    end;


    -- #422: the dates of Add Documents follow the category (expiry / maximum age)
    declare
        l_exp varchar2(4000); l_age varchar2(4000); l_n number; l_m number;
    begin
        l_exp := xxfnd_attach_pkg.date_categories('EXPIRY');
        l_age := xxfnd_attach_pkg.date_categories('AGE');
        select count(*) into l_n from xxfnd_document_categories where enabled_flag = 'Y' and has_expiry_flag = 'Y';
        select count(*) into l_m from xxfnd_document_categories where enabled_flag = 'Y' and max_age_days is not null;
        ok('the categories that expire are listed (' || l_n || ')',
           (l_n = 0 and l_exp is null) or (l_exp is not null and regexp_count(l_exp, ',') + 1 = l_n));
        ok('the categories with a maximum age are listed (' || l_m || ')',
           (l_m = 0 and l_age is null) or (l_age is not null and regexp_count(l_age, ',') + 1 = l_m));
    end;

    dbms_output.put_line(l_pass || ' passed, ' || l_fail || ' failed');
    rollback;
    if l_fail > 0 then raise_application_error(-20999, l_fail || ' check(s) failed'); end if;
end;
/
