# My Work - requirements (COMMON)

Functional requirements of the component. Source of truth: this file (changed in the same PR as the code); the
application summary is `repos/common/docs/README.md`.

## My Tasks (the user's inbox)

- **Purpose:** one inbox for the signed-in user.
- **What it does:** lists the user's tasks and notifications from every application, and opens information requests and configuration changes to act on.
- **Why:** users work from one place across all applications.

* **How it works:** lists the user's open tasks of every application and opens each on its task page.
* **How it's built:** *APEX:* Human Task API (`APEX_HUMAN_TASK`), reports. *Custom:* none.

- **DB objects:** *Own:* none. *Uses:* XXFND\_APPROVAL\_PKG, XXFND\_APPROVAL\_RULE\_PKG, XXFND\_ATTACHED\_DOCUMENTS, XXFND\_NOTIFICATIONS, XXFND\_NOTIFY\_CHANNELS, XXFND\_NOTIFY\_PKG, XXFND\_RFIS, XXFND\_RFI\_PKG, XXFND\_WORKFLOW\_PKG.

* **Shared components:** Authorizations: signed-in-user; Breadcrumb: breadcrumb; Lists: administration; Page groups: administration; Task definitions: RFI\_RESPONSE, RFI\_REVIEW.

## COMMON Home (merged from the former Home component)

- **Purpose:** the landing page of COMMON.
- **What it does:** opens after sign-in, with KPIs and a start point to the setup screens the user may open.
- **Why:** one entry point for IT and delegated administrators.

* **How it works:** shows the user's KPIs and the setup screens their privileges open.
* **How it's built:** *APEX:* page with KPI regions, human task API for task counts. *Custom:* none.

- **DB objects:** *Own:* none. *Uses:* XXFND\_NOTIFY\_PKG, XXFND\_USER\_PKG, XXFND\_WORKFLOW\_PKG.

* **Shared components:** App items: G\_RETURN\_APP, G\_USER\_HOME\_URL; Authorizations: signed-in-user; Breadcrumb: breadcrumb; Lists: module-cards.

## Change - Feature structure (COMMON 145, #399)

- Home and My Tasks are one feature, My Work: pages 1 (COMMON Home), 40 (My Tasks), 43 (Notifications - the user's notifications, from the former Notifications component), 143 (answer / review an information request, whose request logic is in Workflow) and 144 (configuration change). No page number, name or alias changed.
- One privilege set (code `MY_TASKS`, shown as "My Work"): VIEW and MANAGE are held by every role as before; the COMMON Home is the privilege `MY_TASKS.CREATE` ("See the COMMON Home"), held by the Common Administrator and any role the console gives it. It replaces `COMMON_HOME.VIEW` (same holders); the post-login redirect (`USER_HOME`) asks for it. Every other user still goes home to their own application or to My Tasks (upgrade script 42/04).

## Change - Reply to an information request (COMMON 153, #434)
- The reply screen shows **Information Needed** and **Add Documents** first, then **Your Reply**, then the request details.
- The button is **Reply to Information / Documents Request**. After it, the message "Your response was submitted." is shown and the user goes to Home.
