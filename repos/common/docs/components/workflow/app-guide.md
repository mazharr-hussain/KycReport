# Workflow - guide for another application

How an application (KYC is the example) uses the COMMON feature **Workflow**. COMMON data is changed only through the COMMON routines named here, never with INSERT, UPDATE or DELETE. Your schema has SELECT, REFERENCES and EXECUTE on COMMON objects only (script 00c). Every registration adds what is missing and keeps what an administrator changed, so a re-run does nothing; a row of another application is refused (ORA-20186). Run registrations in your install script, after COMMON.

## 1. Run a process
Your workflows and task definitions are APEX shared components of your application; COMMON starts, tracks and ends them so tasks, deadlines and notifications work the same everywhere.
```sql
declare l_wf number;
begin
  l_wf := xxfnd_workflow_pkg.start_process(p_static_id => 'KYC_CASE', p_detail_pk => to_char(l_case_id),
                                           p_initiator => l_user);
  -- later: xxfnd_workflow_pkg.state(l_wf), is_running(l_wf), end_process(l_wf)
  -- complete / cancel the open tasks of a record: complete_open(task_definition, detail_pk, outcome), cancel_open(...)
end;
```
Deadlines and escalation: `xxfnd_workflow_pkg.register_task_setting('KYC', 'KYC_REVIEW', p_due_days => 5, p_reminder_days_before => 1, p_escalation_role_code => 'KYC_HEAD')`. Whether a process runs is switched on the process catalogue (page 147).

## 2. Approvals (who approves what, step by step)
```sql
begin
  xxfnd_approval_rule_pkg.register_type('KYC_CASE', 'KYC', 'Case approval');
  xxfnd_approval_rule_pkg.register_default_rule('KYC', 'KYC_CASE', 'Default', p_steps => apex_t_varchar2('...'));
end;
-- when a record needs approval
l_msg := xxfnd_approval_rule_pkg.start_approval('KYC_CASE', l_txn_id, l_attributes, l_user);
```
Administrators change the rules on pages 148 / 149 / 154 / 155. `decide_task`, `current_approvers`, `cancel` follow the approval.

## 3. Maker-checker on your setup tables
`xxfnd_approval_pkg.register_config_table('KYC', ...)` makes a table controlled: a change waits for an approver (task CONFIG_CHANGE, page 144 in My Work). The screen calls `submit(table, pk)`.

## 4. Ask someone for information (RFI)
```sql
declare l_rfi number; l_token varchar2(200);
begin
  xxfnd_rfi_pkg.create_rfi(p_entity_name => 'XXCMP_REQUESTS', p_pk1_value => '100', p_recipient_type => 'EXTERNAL',   -- USER or EXTERNAL
        
        p_rfi_category => 'DOCUMENTS', p_description => 'Please attach the licence', p_recipient_email => 'a@b.com',
        p_application_code => 'KYC', p_rfi_id => l_rfi, p_token => l_token);
  xxfnd_rfi_pkg.send_email(l_rfi, p_response_url => l_url, p_token => l_token);
end;
```
A colleague answers on page 143 (My Work); an outside person on the public page 50 with a one-time link, no sign-in. Read `is_waiting`, `open_count`; `resolve` and `ask_again` close or repeat it. Do not build an RFI loop of your own.

## 5. Privileges
`WORKFLOW_SETUP.VIEW / CREATE / MANAGE` (shown as "Workflow"; one set for setup, approval rules, the monitor and configuration-change approval). MANAGE also makes a person a business administrator of every task and an approver of configuration changes: give it only to administrators. Page 50 has no privilege.
