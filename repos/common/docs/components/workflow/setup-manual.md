# Workflow - setup manual

## Installation requirements

COMMON (application 135) is installed in schema XXFUSION in the install order of `db/manifest.json` (prerequisites check 00a first; 00b stops an install in the wrong schema).

## Roles and privileges

Privileges `WORKFLOW_SETUP.<action>` for VIEW, CREATE, MANAGE (one set for the whole feature: delegations, deadlines, process catalogue, approval rules, the monitor). MANAGE also makes a person a business administrator of every task and an approver of configuration changes. Page 50 has no privilege (public). The earlier `APPROVAL_SETUP`, `WORKFLOW_MONITOR` and `CHANGE_APPROVALS` privileges are retired (COMMON 145); an install script that still names one gets its replacement.
Roles at install: Common Administrator (COMMON_ADMIN) holds every privilege of an admin feature (19c); other roles get them from the COMMON console.

## Pages

- 50 Provide Information
- 114 Delegations
- 115 Delegation
- 141 Workflow Monitor
- 142 Workflow
- 145 Deadlines and Escalation
- 146 Task Deadline
- 147 Process Catalogue
- 148 Approval Setup
- 149 Approval Rule
- 154 Process
- 155 Approval Group

## Database objects

- tables: `XXFND_APPROVAL_TYPES`, `XXFND_CONFIG_TABLES`, `XXFND_RFIS`, `XXFND_TASK_ALERTS`, `XXFND_TASK_SETTINGS`, `XXFND_WF_DELEGATIONS`, `XXFND_WORKFLOW_PROCESSES` (and the approval rule tables)
- views: `XXFND_CONFIG_CHANGES_V`, `XXFND_QA_HISTORY_V`
- packages: `XXFND_APPROVAL_PKG`, `XXFND_APPROVAL_RULE_PKG`, `XXFND_CONFIG_APPROVAL_PKG`, `XXFND_RFI_PKG`, `XXFND_TASK_PKG`, `XXFND_WORKFLOW_PKG`
- types: `XXFND_APPROVAL_STEP_ROW`, `XXFND_APPROVAL_STEP_TAB`, `XXFND_CONFIG_CHANGE_ROW`, `XXFND_CONFIG_CHANGE_TAB`, `XXFND_QA_ROW`, `XXFND_QA_TAB`
- triggers: `XXFND_APPROVAL_RULES_BI`, `XXFND_APPROVAL_RULE_STEPS_TYPE`, `XXFND_RFIS_BI`

## Connecting an application

See `app-guide.md` (what to register and how to link to the pages).
