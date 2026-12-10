-- Release 145 checks (run as XXFUSION): the feature structure - one privilege set per feature. One section per issue.
-- Read only.
set serveroutput on feedback off
declare
    l_n number;
    l_n2 number;
    procedure check_(p_ok in boolean, p_text in varchar2) is
    begin
        dbms_output.put_line(case when p_ok then 'PASS ' else 'FAIL ' end || p_text);
    end check_;
    -- every old feature code is gone, with its privileges and role grants
    procedure gone_(p_feature in varchar2) is
        l_f number; l_p number; l_rp number; l_fp number;
    begin
        select count(*) into l_f  from xxfnd_features where feature_code = p_feature;
        select count(*) into l_p  from xxfnd_privileges where feature_code = p_feature;
        select count(*) into l_rp from xxfnd_role_privileges where privilege_code like p_feature || '.%';
        select count(*) into l_fp from xxfnd_feature_pages where feature_code = p_feature;
        check_(l_f + l_p + l_rp + l_fp = 0, 'feature ' || p_feature || ' is retired (feature, privileges, grants, pages)');
    end gone_;
    -- the pages belong to the feature
    procedure pages_(p_feature in varchar2, p_pages in varchar2) is
        l_exp number := regexp_count(p_pages, ',') + 1;
        l_got number;
    begin
        select count(*) into l_got from xxfnd_feature_pages
         where app_alias = 'COMMON' and feature_code = p_feature
           and page_id in (select to_number(column_value) from table(apex_string.split(p_pages, ',')));
        check_(l_got = l_exp, p_feature || ' holds pages ' || p_pages || ' (' || l_got || ' of ' || l_exp || ')');
    end pages_;
begin
    select count(*) into l_n from user_objects where status <> 'VALID';
    check_(l_n = 0, 'no invalid object (' || l_n || ')');

    ---------------------------------------------------------------- COMMON 148 (#415): the features belong to COMMON
    select count(*) into l_n from xxfnd_features f join xxfnd_applications a on a.application_id = f.application_id
     where a.application_code <> 'COMMON'
       and f.feature_code in ('ATTACHMENTS', 'NOTIFICATIONS', 'USAGE_FEEDBACK', 'MY_TASKS', 'PLATFORM_ACTIVITY', 'LOOKUPS',
                              'USERS_ACCESS', 'APPLICATIONS', 'WORKFLOW_SETUP');
    check_(l_n = 0, 'the features of the restructure belong to COMMON (' || l_n || ' owned by another application)');

    ---------------------------------------------------------------- #395 attachments
    gone_('DOCUMENTS');
    pages_('ATTACHMENTS', '47,48,49,130,131,132,133,134,135,136,137');
    select count(*) into l_n from xxfnd_privileges where feature_code = 'ATTACHMENTS' and action_code in ('VIEW', 'CREATE', 'MANAGE');
    check_(l_n = 3, 'ATTACHMENTS has VIEW, CREATE and MANAGE');

    ---------------------------------------------------------------- #396 communications (the set is NOTIFICATIONS, shown as Communications)
    gone_('COMMUNICATIONS');
    pages_('NOTIFICATIONS', '45,46,109,110,116,117');
    select count(*) into l_n from xxfnd_features where feature_code = 'NOTIFICATIONS' and feature_name = 'Communications';
    check_(l_n = 1, 'the feature is named Communications');

    ---------------------------------------------------------------- #397 feedback (the set is USAGE_FEEDBACK, shown as Feedback)
    gone_('GIVE_FEEDBACK');
    pages_('USAGE_FEEDBACK', '171,172,173');
    select count(*) into l_n from xxfnd_features where feature_code = 'USAGE_FEEDBACK' and feature_name = 'Feedback';
    check_(l_n = 1, 'the feature is named Feedback');

    ---------------------------------------------------------------- #399 my-work (the set is MY_TASKS, shown as My Work)
    gone_('COMMON_HOME');
    pages_('MY_TASKS', '1,40,43,143,144');
    select count(*) into l_n from xxfnd_privileges where feature_code = 'MY_TASKS' and action_code in ('VIEW', 'MANAGE', 'CREATE');
    check_(l_n = 3, 'MY_TASKS has VIEW, MANAGE and CREATE (the COMMON Home)');
    select count(*) into l_n from xxfnd_role_privileges where role_code = 'COMMON_ADMIN' and privilege_code = 'MY_TASKS.CREATE';
    check_(l_n = 1, 'the Common Administrator sees the COMMON Home');

    ---------------------------------------------------------------- #400 platform (the set is PLATFORM_ACTIVITY, shown as Platform)
    gone_('DATA_MODEL'); gone_('DATA_TOOLS'); gone_('AUDIT_LOG'); gone_('RETENTION');
    pages_('PLATFORM_ACTIVITY', '111,112,170,175,176,177,178');
    select count(*) into l_n from xxfnd_feature_pages where app_alias = 'COMMON' and page_id = 113;
    check_(l_n = 0, 'page 113 is no longer mapped');
    select count(*) into l_n from apex_application_pages where application_id = (select application_id from xxfnd_applications where application_code = 'COMMON') and page_id = 113;
    check_(l_n = 0, 'page 113 is gone from the application');
    select count(*) into l_n from xxfnd_features where feature_code = 'PLATFORM_ACTIVITY' and feature_name = 'Platform' and feature_group = 'PLATFORM';
    check_(l_n = 1, 'the feature is Platform, in the module Platform');
    select count(*) into l_n from xxfnd_setup_types where feature_code in ('AUDIT_LOG', 'RETENTION') or form_page_id = 113;
    check_(l_n = 0, 'no setup type points to a retired feature or page 113');

    ---------------------------------------------------------------- #401 reference-data (the set is LOOKUPS, shown as Reference Data)
    gone_('FLEXFIELDS');
    pages_('LOOKUPS', '101,102,150,151,152,153');
    select count(*) into l_n from xxfnd_features where feature_code = 'LOOKUPS' and feature_name = 'Reference Data';
    check_(l_n = 1, 'the feature is named Reference Data');
    select count(*) into l_n from xxfnd_setup_types where feature_code = 'FLEXFIELDS';
    check_(l_n = 0, 'the flexfield setup types belong to Reference Data');

    ---------------------------------------------------------------- #402 security (the set is USERS_ACCESS, shown as Security)
    gone_('ROLES_PRIVILEGES'); gone_('DATA_SECURITY');
    -- page 183 (Assign, a dialog) belongs to no feature: it was never mapped
    pages_('USERS_ACCESS', '103,104,105,106,107,108,180,181,182,184,186');
    select count(*) into l_n from xxfnd_features where feature_code = 'USERS_ACCESS' and feature_name = 'Security';
    check_(l_n = 1, 'the feature is named Security');
    -- the Common Administrator is never without access to the security pages
    select count(*) into l_n from xxfnd_role_privileges where role_code = 'COMMON_ADMIN'
       and privilege_code in ('USERS_ACCESS.VIEW', 'USERS_ACCESS.CREATE', 'USERS_ACCESS.MANAGE');
    check_(l_n = 3, 'the Common Administrator holds View, Create and Manage of Security');
    select count(*) into l_n from xxfnd_feature_pages where app_alias = 'COMMON' and feature_code = 'USERS_ACCESS' and tab_label is not null;
    select count(distinct tab_sequence) into l_n2 from xxfnd_feature_pages where app_alias = 'COMMON' and feature_code = 'USERS_ACCESS' and tab_label is not null;
    check_(l_n = l_n2, 'the tabs of Security have their own order (' || l_n || ' tabs)');

    ---------------------------------------------------------------- #394 applications (the set is APPLICATIONS)
    gone_('APP_SETTINGS'); gone_('OPTIONAL_FEATURES'); gone_('APPLICATION_MENU');
    pages_('APPLICATIONS', '160,162,163,164,165,166,167,168,169,10020,10021,10022,10023');

    ---------------------------------------------------------------- #403 workflow (the set is WORKFLOW_SETUP, shown as Workflow)
    gone_('APPROVAL_SETUP'); gone_('WORKFLOW_MONITOR'); gone_('CHANGE_APPROVALS');
    pages_('WORKFLOW_SETUP', '114,115,141,142,145,146,147,148,149,154,155');
    select count(*) into l_n from xxfnd_role_privileges where role_code = 'SUPER_ADMIN' and privilege_code = 'WORKFLOW_SETUP.MANAGE';
    check_(l_n = 1, 'the Super Administrator is a business administrator of every task');

    ---------------------------------------------------------------- an application's install script that names a retired privilege still works
    select count(*) into l_n from xxfnd_privileges where feature_code in
           ('DOCUMENTS', 'COMMUNICATIONS', 'GIVE_FEEDBACK', 'COMMON_HOME', 'DATA_MODEL', 'DATA_TOOLS', 'AUDIT_LOG', 'RETENTION', 'FLEXFIELDS',
            'ROLES_PRIVILEGES', 'DATA_SECURITY', 'APP_SETTINGS', 'OPTIONAL_FEATURES', 'APPLICATION_MENU', 'APPROVAL_SETUP', 'WORKFLOW_MONITOR',
            'CHANGE_APPROVALS');
    check_(l_n = 0, 'no retired privilege is left (' || l_n || ')');
    -- COMMON 149 (#424): no page of another application stays registered under a retired COMMON feature
    select count(*) into l_n from xxfnd_feature_pages
     where upper(app_alias) <> 'COMMON'
       and feature_code in ('DOCUMENTS', 'COMMUNICATIONS', 'GIVE_FEEDBACK', 'COMMON_HOME', 'DATA_MODEL', 'DATA_TOOLS', 'AUDIT_LOG',
                            'RETENTION', 'FLEXFIELDS', 'ROLES_PRIVILEGES', 'DATA_SECURITY', 'APP_SETTINGS', 'OPTIONAL_FEATURES',
                            'APPLICATION_MENU', 'APPROVAL_SETUP', 'WORKFLOW_MONITOR', 'CHANGE_APPROVALS');
    check_(l_n = 0, 'no page of another application is registered under a retired feature (' || l_n || ')');
end;
/
