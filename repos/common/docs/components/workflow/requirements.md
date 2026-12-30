# Workflow - requirements (COMMON)

Functional requirements of the component. Source of truth: this file (changed in the same PR as the code); the
application summary is `repos/common/docs/README.md`.

## Workflow setup

- **Purpose:** the workflow engine around APEX workflows and tasks.
- **What it does:** manages workflow start, end and state; task deadlines and escalation; the process catalogue (which workflows are on for each application); approval delegations.
- **Why:** one workflow engine for all applications.

* **How it works:** applications start, end and query workflows through COMMON; an automation applies task deadlines and escalation.
* **How it's built:** *APEX:* Workflows, Human Tasks, automation (task deadlines), interactive grids and forms. *Custom:* `XXFND_WORKFLOW_PKG`, 3 tables.

- **DB objects:** *Own:* Tables: XXFND\_TASK\_ALERTS, XXFND\_TASK\_SETTINGS, XXFND\_WF\_DELEGATIONS; Packages: XXFND\_WORKFLOW\_PKG. *Uses:* XXFND\_APPLICATIONS, XXFND\_APPROVAL\_RULES, XXFND\_APPROVAL\_RULE\_PKG, XXFND\_APPROVAL\_RULE\_STEPS, XXFND\_APPROVAL\_TYPES, XXFND\_ROLES, XXFND\_WORKFLOW\_PROCESSES.

* **Shared components:** App items: G\_ADMIN\_APP, G\_ADMIN\_LOCK; Authorizations: page-create, page-manage, page-submit, page-view; Automations: task-deadlines; Breadcrumb: breadcrumb; LOVs: lov-employees, lov-roles, lov-task-definitions; Lists: administration; Page groups: administration; Workflows: RFI.

## Delegation and absence rules (planned)

- **Purpose:** keep approvals moving while someone is away.
- **What it does:** a user records "not available from date to date" with a comment, and delegates, transfers or reassigns all approvals, or those of chosen processes, to a named person. Users set rules for themselves; administrators for anyone. Every workflow checks these rules when it assigns an approval.
- **Why:** delegation covers approvals only, never page or data access.

* **How it works (planned):** when a task is assigned, COMMON checks the absence rules and assigns it to the substitute.
* **How it's built (planned):** *APEX:* Human Task delegation API. *Custom:* absence-rule table and checks in `XXFND_WORKFLOW_PKG`.

## Approval setup (from the former approval setup component)

- **Purpose:** who approves which record, step by step.
- **What it does:** approval types and rules, with conditions, steps and approvers.
- **Why:** approval chains are data, not code.

* **How it works:** the application passes its record's attributes; the matching rule gives the steps and approvers; each step becomes an approval task.
* **How it's built:** *APEX:* Human Tasks, interactive grids, forms. *Custom:* `XXFND_APPROVAL_RULE_PKG`, 7 tables.

- **DB objects:** *Own:* Tables: XXFND\_APPROVAL\_RULES, XXFND\_APPROVAL\_RULE\_CONDS, XXFND\_APPROVAL\_RULE\_STEPS, XXFND\_APPROVAL\_TXNS, XXFND\_APPROVAL\_TXN\_STEPS, XXFND\_APPROVAL\_TYPES, XXFND\_APPROVAL\_TYPE\_ATTRS; Packages: XXFND\_APPROVAL\_RULE\_PKG; Types: XXFND\_APPROVAL\_STEP\_ROW, XXFND\_APPROVAL\_STEP\_TAB; Triggers: XXFND\_APPROVAL\_RULES\_BI, XXFND\_APPROVAL\_RULE\_STEPS\_TYPE. *Uses:* XXFND\_LOOKUP\_VALUES\_VL, XXFND\_ROLES, XXHR\_EMPLOYEES.

* **Shared components:** App items: G\_ADMIN\_APP; Authorizations: page-create, page-manage, page-submit, page-view; Breadcrumb: breadcrumb; Lists: administration; Page groups: administration.

## Workflow monitor (from the former workflow monitor component)

- **Purpose:** business administration of running workflows and tasks.
- **What it does:** suspends, resumes, retries, reassigns and delegates workflows and tasks of every application.
- **Why:** administrators act on anyone's behalf from one place.

* **How it works:** administrators see every workflow and task and act on them as business administrators.
* **How it's built:** *APEX:* workflow and task views and APIs, reports. *Custom:* none.

- **DB objects:** *Own:* none. *Uses:* XXFND\_APPLICATIONS, XXFND\_WORKFLOW\_PKG.

* **Shared components:** Authorizations: page-manage, page-view; Breadcrumb: breadcrumb; LOVs: lov-employees; Lists: administration; Page groups: administration.

## Configuration-change approvals (from the former change approvals component)

- **Purpose:** maker-checker on setup data of every application.
- **What it does:** a change to a controlled setup table waits for approval; the approver acts on it from My Tasks.
- **Why:** setup changes are controlled without code in the application.

* **How it works:** a change to a controlled table is held as pending and starts the CONFIG\_CHANGE workflow; approval applies it, rejection discards it.
* **How it's built:** *APEX:* Workflow and task definition CONFIG\_CHANGE. *Custom:* `XXFND_APPROVAL_PKG`, 1 table, 1 view.

- **DB objects:** *Own:* Tables: XXFND\_CONFIG\_TABLES; Views: XXFND\_CONFIG\_CHANGES\_V; Packages: XXFND\_APPROVAL\_PKG; Types: XXFND\_CONFIG\_CHANGE\_ROW, XXFND\_CONFIG\_CHANGE\_TAB.

* **Shared components:** Task definitions: CONFIG\_CHANGE; Workflows: CONFIG\_CHANGE.

## Information requests (RFI) (from the former information requests component)

- **Purpose:** ask a colleague or an outside person for information on a record.
- **What it does:** the application raises the request; a colleague answers from My Tasks, an outside person on a public page through a one-time link; the raiser reviews the answer.
- **Why:** one RFI process, with e-mail and an answer page, for every application.

* **How it works:** the RFI workflow sends the question, waits for the answer (task or public page), then has the raiser review it, looping until resolved.
* **How it's built:** *APEX:* Workflow RFI, task definitions RFI\_RESPONSE and RFI\_REVIEW, public page with a one-time token. *Custom:* `XXFND_RFI_PKG`, 2 tables, 1 view.

- **DB objects:** *Own:* Tables: XXFND\_RFIS, XXFND\_RFI\_ROUNDS; Views: XXFND\_QA\_HISTORY\_V; Packages: XXFND\_RFI\_PKG; Types: XXFND\_QA\_ROW, XXFND\_QA\_TAB; Triggers: XXFND\_RFIS\_BI.

* **Shared components:** Lists: administration; Page groups: administration; Task definitions: RFI\_RESPONSE, RFI\_REVIEW; Workflows: RFI.

## Change - Processes and approval groups (COMMON 113) [workflow setup]

- The Process Catalogue lists one row per process (for example KYC case approval, KYC request approval); each process opens its Process page with its approval rules and its approval groups.
- An approval group is a named set of approvers of a process: roles (their active users) and users. A rule level can name a group instead of one role or user; anyone in the group can approve.
- Fixes: the Server form (ORA-00937) and the User form (grid columns) open again.

## Change - Delegations through routines (COMMON 123) [workflow setup]

- An application (or its tests) creates and ends a delegation with `XXFND_WORKFLOW_PKG.ADD_DELEGATION` / `END_DELEGATION` - never by writing XXFND_WF_DELEGATIONS. In an APEX session: Workflow Setup - Manage, or the delegator is the signed-in user (I-012).

## Change - Cancel a delegation that starts today (COMMON 131) [workflow setup]

- `XXFND_WORKFLOW_PKG.END_DELEGATION` removes a delegation that has not started, or starts today, when it is ended today or before (the default): a delegation is active the whole day it ends on, so it could not be cancelled before. A later end date only shortens the delegation, as before; one that started earlier ends on the given day, as before.

## Change - Processes and approval groups (COMMON 113) [approval setup]

- The Process Catalogue lists one row per process (for example KYC case approval, KYC request approval); each process opens its Process page with its approval rules and its approval groups.
- An approval group is a named set of approvers of a process: roles (their active users) and users. A rule level can name a group instead of one role or user; anyone in the group can approve.
- Fixes: the Server form (ORA-00937) and the User form (grid columns) open again.

## Change - Approval groups in their own column; rules switched by a routine (COMMON 123) [approval setup]

- A Group level keeps its approval group in its own column (GROUP_CODE) on the rule levels and on the approval steps of a record; ROLE_CODE is for a Role level only. Existing group levels are moved on upgrade (I-026).
- The rule screen (page 149) shows a Role column and a Group column instead of one "Role / Group" column.
- An application switches one of its approval rules off and on with `XXFND_APPROVAL_RULE_PKG.SET_RULE_ENABLED` - never by changing the table (I-013).

## Change - Menu group page, RFI lookups (COMMON 111) [information requests]

- Clicking a menu group opens its group page (page 100): the group's entries the user may open, as cards. The breadcrumb's group level opens the same page. Works for every application's menu.
- `RFI_STATUS`, `RFI_RECIPIENT_TYPE` and `RFI_CATEGORY` are shared COMMON lookups.
- The `KYC_USER` scheme is retired; every application uses `APP_USER` (KYC must switch: COMMON-ISSUES C18).
- Fix: the release 109 install of `XXFND_SERVERS_V` failed in SQL Developer (a comment ending with `;`).
- Retention stays a placeholder.

## Change - Feature structure (COMMON 145, #403)

- Workflow Setup (delegations, deadlines, process catalogue), Approval Setup, Workflow Monitor, Change Approvals and Information Requests are one feature folder, Workflow: pages 114, 115, 141, 142, 145 - 149, 154, 155 and the public page 50 (Provide Information), the workflow, task, approval, configuration-change and RFI packages, tables, types, triggers, task definitions and workflows. Page 143 (answer an information request from My Tasks) is in My Work and calls the RFI package here. No page number, name or alias changed.
- One privilege set (code `WORKFLOW_SETUP`, shown as "Workflow"; VIEW, CREATE, MANAGE): roles that held `APPROVAL_SETUP`, `WORKFLOW_MONITOR` or `CHANGE_APPROVALS` keep the same level. Because it is one set, whoever maintains the workflow setup is also a business administrator of every task (the holders of Workflow - Manage, see `BUSINESS_ADMINS`) and an approver of configuration changes (task definition CONFIG_CHANGE), and the other way round: KYC's System Administrator (Monitor) and compliance roles (Change Approvals) now reach the setup pages (upgrade script 42/09). Page 50 stays public without a privilege.
- An application's install script that still names a retired privilege (for example `WORKFLOW_MONITOR.MANAGE`) gets the privilege that replaced it (`XXFND_PRIVILEGE_PKG.ADD_ROLE_PRIVILEGE`).

## Change - Master-data forms: one set of buttons, Submit (COMMON 149)

- Every master-data form shows its buttons by the record's status (one rule in `XXFND_APPROVAL_PKG.ACTION_ALLOWED`):

| Status | Buttons |
|---|---|
| New / Draft | Cancel, Save as Draft, Submit |
| Rejected | Cancel, Save as Draft, Resubmit |
| Pending approval | Cancel only (the approver decides) |
| Approved | Cancel, Save (a change goes through approval again when approval is on; otherwise saved at once) |

- **Delete:** only Draft and Rejected records. An approved record is switched off (Enabled), not deleted.
- **Submit:** approval on for the table -> pending approval and the CONFIG_CHANGE workflow. Approval off -> approved at once, no task. Approval is off when the table is registered with approval flag N, or when its application switched the CONFIG_CHANGE workflow off (Process Catalogue).
- Routines for forms: `ACTION_ALLOWED`, `ASSERT_ACTION` (ORA-20127), `SAVE_DRAFT`, `SUBMIT_CHANGE`; `APPLY_RULES` takes the table name (a trigger that passes it follows the switch; one that does not is unchanged).
- Forms in applications use the same routines (KYC pages 139 and 162, KYC 122).

## Change - Documents required in a reply (COMMON 153, #434)
- A request for information of category Missing document can be answered only when at least one document was added in the current round (a removed document does not count). Message: "Add the documents that were requested (Add Documents), then send your reply."
