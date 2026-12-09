# Workflow

COMMON component, module Workflow (feature codes `WORKFLOW_SETUP`, `APPROVAL_SETUP`, `WORKFLOW_MONITOR`, `CHANGE_APPROVALS`: privileges not merged yet, see Roles and privileges).

## Purpose
One workflow engine around APEX workflows and tasks: start / end / state, deadlines and escalation, delegations, the process catalogue (which application workflows are switched on), approval rules (who approves which record, step by step), the monitor of running workflows and tasks, maker-checker approval of configuration changes, and information requests (RFI) with the answer loop.

## Usage
Pages 114 / 115 (delegations), 145 / 146 (task deadlines and escalation), 147 (process catalogue), 148 / 149 (approval types and rules), 154 (process), 155 (approval group), 141 / 142 (workflow monitor: suspend, resume, retry, reassign, delegate). The RFI is created by the application; the answer is given on COMMON page 143 (My Work) or, by an outside person, on the public page 50 with a one-time link. A change to a controlled setup table waits for approval; the approver acts on page 144 (My Work).

## Benefit
Approval chains, deadlines and information requests are data and one tested process for every application, not code in the application.

## Depends on (objects of these components are named in its files)
applications, attachments, communications, integrations, my-work, platform, reference-data, security

## Used by (COMMON components)
applications, communications, integrations, my-work, platform, reference-data, security

## Installation requirements
COMMON (application 135) is installed in schema XXFUSION in the install order of `db/manifest.json` (prerequisites check 00a first; 00b stops an install in the wrong schema).

## Application objects
### Pages
- 50 Provide Information (`pages/p00050-provide-information.apx`, public: no sign-in, one-time token)
- 114 Delegations (`pages/p00114-delegations.apx`), 115 Delegation (`pages/p00115-delegation.apx`)
- 141 Workflow Monitor (`pages/p00141-workflow-monitor.apx`), 142 Workflow (`pages/p00142-workflow.apx`)
- 145 Deadlines and Escalation (`pages/p00145-deadlines-and-escalation.apx`), 146 Task Deadline (`pages/p00146-task-deadline.apx`)
- 147 Process Catalogue (`pages/p00147-process-catalogue.apx`)
- 148 Approval Setup (`pages/p00148-approval-setup.apx`), 149 Approval Rule (`pages/p00149-approval-rule.apx`)
- 154 Process (`pages/p00154-process.apx`), 155 Approval Group (`pages/p00155-approval-group.apx`)

### Shared components
- `shared-components/automations/` (task deadlines), `shared-components/lovs/`
- `shared-components/task-definitions/` (CONFIG-CHANGE, RFI-RESPONSE, RFI-REVIEW), `shared-components/workflows/` (CONFIG-CHANGE, RFI)

## Database objects (schema XXFUSION)
- tables: `XXFND_APPROVAL_TYPES`, `XXFND_CONFIG_TABLES`, `XXFND_RFIS`, `XXFND_TASK_ALERTS`, `XXFND_TASK_SETTINGS`, `XXFND_WF_DELEGATIONS`, `XXFND_WORKFLOW_PROCESSES` (and the approval rule tables)
- views: `XXFND_CONFIG_CHANGES_V`, `XXFND_QA_HISTORY_V`
- packages: `XXFND_APPROVAL_PKG`, `XXFND_APPROVAL_RULE_PKG`, `XXFND_CONFIG_APPROVAL_PKG`, `XXFND_RFI_PKG`, `XXFND_TASK_PKG`, `XXFND_WORKFLOW_PKG`
- types: `XXFND_APPROVAL_STEP_ROW`, `XXFND_APPROVAL_STEP_TAB`, `XXFND_CONFIG_CHANGE_ROW`, `XXFND_CONFIG_CHANGE_TAB`, `XXFND_QA_ROW`, `XXFND_QA_TAB`
- triggers: `XXFND_APPROVAL_RULES_BI`, `XXFND_APPROVAL_RULE_STEPS_TYPE`, `XXFND_RFIS_BI`

## Roles and privileges
Privileges today: `WORKFLOW_SETUP.<action>` (delegations, deadlines, process catalogue), `APPROVAL_SETUP.<action>` (approval rules), `WORKFLOW_MONITOR.<action>` (VIEW, MANAGE: business administrator of every workflow and task; Super Administrator, granted from the console only) and `CHANGE_APPROVALS.<action>` (the approvers of configuration changes). They are NOT merged into one set yet: one set would make every setup administrator a business administrator of every task, and every approver a setup administrator. Page 50 has no privilege (public). Decision pending (COMMON 145, #403).
Roles at install: Common Administrator (COMMON_ADMIN) holds every privilege of an admin feature (19c); other roles get them from the COMMON console.

## How another application uses it
1. The application is onboarded (Applications, or its own install with the generic script 00c-onboard-with-common.sql). 2. Its schema gets the grants (SELECT, REFERENCES, EXECUTE - no INSERT, UPDATE or DELETE) and creates synonyms for the COMMON objects (script 00c does both). 3. It registers its rows through the COMMON REGISTER_* routines and changes COMMON data only through COMMON routines (golden rule; no direct SQL). 4. It links to COMMON pages with link type "page in a different application" (`app: COMMON`, same session). 5. Its users get the privileges through roles in the COMMON console.

An application starts its processes with `XXFND_WORKFLOW_PKG.START_PROCESS`, registers approval types and rules with `XXFND_APPROVAL_RULE_PKG.REGISTER_*`, controlled setup tables with `XXFND_APPROVAL_PKG.REGISTER_CONFIG_TABLE`, and creates an RFI with `XXFND_RFI_PKG.CREATE_RFI` (then `SEND_EMAIL`; reads `OPEN_COUNT` / `IS_WAITING`).

### Public routines
- `XXFND_WORKFLOW_PKG`: BUSINESS_ADMINS, CANCEL_OPEN, CAN_REQUEST_INFO, COMMON_APPLICATION_ID, COMPLETE_OPEN, CREATE_TASK, DUE_DATE, EMAIL_ENABLED, END_PROCESS, INFO_TASK, IS_RUNNING, LAST_COMMENT, MONITOR_TASK, MONITOR_WORKFLOW, NOTIFY_CREATED, ON_TASK_EVENT, OPEN_TASK_COUNT, PROCESS_DEADLINES, PROCESS_OF_TASK, REGISTER_TASK_SETTING, SET_PROCESS_ENABLED, SET_WORKSPACE_EMAIL, START_PROCESS, STATE, SYNC_PROCESSES, TASK_MESSAGES, TASK_RECORD, UNREGISTER_APPLICATION, UNREGISTER_CONFIG_TABLE, USERS_IN_ROLE, USERS_WITH_PRIVILEGE, VACATION_RULE, WORKFLOW_APPLICATION, WORKFLOW_ENABLED (registration: REGISTER_TASK_SETTING)
- `XXFND_APPROVAL_RULE_PKG`: ADD_APPROVER, APPROVAL_ERROR, APPROVER_LABEL, APPROVER_TYPE_AVAILABLE, CANCEL, CURRENT_APPROVERS, CURRENT_POSITION, CURRENT_ROLE, CURRENT_STEP_NAME, DECIDE_TASK, IS_STARTED, MATCHING_RULE, NEXT_STEP, OPEN_COUNT, REGISTER_DEFAULT_RULE, REGISTER_RULE, REGISTER_TYPE, START_APPROVAL, STEPS, STEP_COUNT, STEP_DUE_DATE, UNREGISTER_APPLICATION, UNREGISTER_RULE, UNREGISTER_TYPE (registration: REGISTER_DEFAULT_RULE, REGISTER_RULE, REGISTER_TYPE)
- `XXFND_APPROVAL_PKG`: APPLY_RULES, APPROVE, APPROVE_CHANGE, CONFIG_CHANGES, IS_CONTROLLED, IS_PENDING, REGISTER_CONFIG_TABLE, REJECT, REJECT_CHANGE, REQUEST, SUBMIT, TASK_CHANGE (registration: REGISTER_CONFIG_TABLE)
- `XXFND_RFI_PKG`: ANSWER_WAIT, ASK_AGAIN, CREATE_RFI, IS_EXTERNAL, IS_WAITING, OPEN_COUNT, QUESTION_BY_TOKEN, RECIPIENT, RESOLVE, RESPOND, RESPOND_BY_TOKEN, REVIEWERS, SEND_EMAIL, SYNC_SEQUENCES, TASK_CREATED, TASK_DUE_DATE, TASK_MESSAGES, TASK_VALUES

## Tests
- in `features/workflow/tests/` (approval groups) and `../../tests/` (whole application)

## Files
See `repos/common/docs/components/workflow/technical.md` (generated on every build): pages, database objects, shared components, configuration and tests.
