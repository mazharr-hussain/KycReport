# Usage Feedback - requirements (COMMON)

Functional requirements of the component. Source of truth: this file (changed in the same PR as the code); the
application summary is `repos/common/docs/README.md`.

## Usage feedback

- **Purpose:** follow up the feedback people gave.
- **What it does:** IT reads feedback from every application and follows it up.
- **Why:** all feedback in one place.

* **How it works:** IT sees all feedback and records its follow-up status.
* **How it's built:** *APEX:* feedback views, reports. *Custom:* none.

- **DB objects:** *Own:* none. *Uses:* XXFND\_APPLICATIONS, XXFND\_APPLICATION\_PKG.

* **Shared components:** Authorizations: page-manage, page-view; Breadcrumb: breadcrumb; Lists: administration; Page groups: administration.

## Give feedback (merged from the former Give Feedback component)

- **Purpose:** anyone gives feedback on the page they are on, in any application.
- **What it does:** one feedback form, opened from each application's navigation bar.
- **Why:** one feedback form for all applications.

* **How it works:** the navigation bar link passes the application and page; the feedback is stored with them.
* **How it's built:** *APEX:* modal page, feedback storage. *Custom:* none.

- **DB objects:** *Own:* none. *Uses:* XXFND\_APPLICATIONS, XXFND\_APPLICATION\_PKG.

* **Shared components:** Authorizations: signed-in-user; Breadcrumb: breadcrumb; Lists: administration; Page groups: administration.

## Change - Feature structure (COMMON 145, #397)

- Give Feedback and Usage Feedback are one feature, Feedback: page 173 (give feedback, every signed-in user) and pages 171 / 172 (read and follow up, administrators). No page number, name or alias changed.
- One privilege set (code `USAGE_FEEDBACK`, shown as "Feedback"; VIEW, MANAGE): the retired `GIVE_FEEDBACK` set gave View and Create to every role, but page 173 is open to every signed-in user and nothing checked those privileges, so nobody loses access (upgrade script 42/03).
