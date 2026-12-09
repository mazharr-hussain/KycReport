# Workflow - user guide

**What it is for.** One workflow engine around APEX workflows and tasks: start / end / state, deadlines and escalation, delegations, the process catalogue (which application workflows are switched on), approval rules (who approves which record, step by step), the monitor of running workflows and tasks, maker-checker approval of configuration changes, and information requests (RFI) with the answer loop.

**Who uses it and how.** Pages 114 / 115 (delegations), 145 / 146 (task deadlines and escalation), 147 (process catalogue), 148 / 149 (approval types and rules), 154 (process), 155 (approval group), 141 / 142 (workflow monitor: suspend, resume, retry, reassign, delegate). The RFI is created by the application; the answer is given on COMMON page 143 (My Work) or, by an outside person, on the public page 50 with a one-time link. A change to a controlled setup table waits for approval; the approver acts on page 144 (My Work).

**Benefit.** Approval chains, deadlines and information requests are data and one tested process for every application, not code in the application.

## Before you start

Privileges `WORKFLOW_SETUP.<action>` for VIEW, CREATE, MANAGE (one set for the whole feature: delegations, deadlines, process catalogue, approval rules, the monitor). MANAGE also makes a person a business administrator of every task and an approver of configuration changes. Page 50 has no privilege (public). The earlier `APPROVAL_SETUP`, `WORKFLOW_MONITOR` and `CHANGE_APPROVALS` privileges are retired (COMMON 145); an install script that still names one gets its replacement.
Roles at install: Common Administrator (COMMON_ADMIN) holds every privilege of an admin feature (19c); other roles get them from the COMMON console.

## Step by step

### Provide Information (page 50)

Secure page for a person without an account to answer a request for information.

*This page is for an outside person and needs the one-time link from the e-mail.*

### Delegations (page 114)

See the feature purpose above.

### Delegation (page 115)

While active, the delegate receives and may act on the delegator's workflow steps.

*This page is opened from another page (a dialog); it is not opened from the menu.*

### Workflow Monitor (page 141)

Every workflow of every application in the workspace, with its state. Open a workflow to suspend, resume, retry or terminate it, or to reassign, delegate or release one of its tasks on anyone's behalf (Workflow Monitor - Manage).

### Workflow (page 142)

One workflow with its tasks. Suspend stops it until it is resumed; Retry runs a faulted step again; Terminate ends it and its open tasks. For a task: Reassign makes the chosen user its owner, Delegate lets the chosen user act on it too, Release gives it back to its potential owners. These actions need Workflow Monitor - Manage.

*This page is opened from another page (a dialog); it is not opened from the menu.*

### Deadlines and Escalation (page 145)

When each kind of task is due, when its owners get a reminder, and which role receives it once overdue. The daily Task deadlines automation sends the reminders and escalations.

### Task Deadline (page 146)

Due date, reminder and escalation for one kind of task. Applies to tasks created from now on.

*This page is opened from another page (a dialog); it is not opened from the menu.*

### Process Catalogue (page 147)

The workflow processes of every application: approval workflow on or off (off: records are auto-approved) and e-mail on or off; e-mail for the workspace (all applications). Their shape is maintained by developers (App Builder) and deployed as a release.

### Approval Setup (page 148)

Who approves each process of each application. Every process (transaction type) has rules; the rule whose conditions match a transaction best applies, and its approvers approve one after the other. Approvers can add further approvers while a transaction is being approved.

### Approval Rule (page 149)

A rule of a process: when its conditions match a transaction (every attribute listed has one of its values), its approvers approve in order. The rule matching most attributes applies; then the lowest priority. A rule without conditions applies to every transaction no other rule matches.

*This page is opened from another page (a dialog); it is not opened from the menu.*

### Process (page 154)

One approval process (release 113): its approval rules (when they apply and who approves at each level, in order) and its approval groups (named sets of approvers - roles and users - that a level can name instead of one role or user). Opened from the Process Catalogue.

### Approval Group (page 155)

An approval group of a process (release 113) - a named set of approvers. Its members are roles (every active user of the role) and users; a rule level that names the group can be approved by any of them.

*This page is opened from another page (a dialog); it is not opened from the menu.*

## More

Video and subtitles: `video.md`, `subtitles.vtt`. For developers of another application: `app-guide.md`.
