# Communications

COMMON component, module Workflow (feature code `NOTIFICATIONS`, shown as "Communications").

## Purpose
The e-mails with outside people of a record of any application (send, record a received one, history), and the e-mail and in-app notification templates, delivery rules and log.

## Usage
Pages 45 (history of a record) and 46 (E-mail), opened from the application. Pages 109 / 110 (notification templates), 116 (delivery rules: e-mail, in-app, push), 117 (notification log). Page 43 (the user's notifications) is in My Work.

## Benefit
One e-mail history for every record and one set of notification templates and rules, sent the same way for every application, without e-mail screens in the application.

## Depends on (objects of these components are named in its files)
applications, attachments, security, integrations, my-work, workflow

## Used by (COMMON components)
applications, my-work, platform, reference-data, security, workflow

## Installation requirements
COMMON (application 135) is installed in schema XXFUSION in the install order of `db/manifest.json` (prerequisites check 00a first; 00b stops an install in the wrong schema). APEX e-mail (SMTP) for e-mail; settings MAIL_FROM and MAIL_FOOTER of COMMON.

## Application objects
### Pages
- 45 Communications (`pages/p00045-communications.apx`)
- 46 E-mail (`pages/p00046-e-mail.apx`)
- 109 Notification Templates (`pages/p00109-notification-templates.apx`)
- 110 Notification Template (`pages/p00110-notification-template.apx`)
- 116 Notification Delivery (`pages/p00116-notification-delivery.apx`)
- 117 Notification Log (`pages/p00117-notification-log.apx`)

### Shared components
- `shared-components/lovs/lov-applications-enabled.apx`, `shared-components/lovs/lov-notification-templates.apx`

## Database objects (schema XXFUSION)
- tables: `XXFND_COMMUNICATIONS`, `XXFND_NOTIFICATION_TEMPLATES`, `XXFND_NOTIFICATIONS`, `XXFND_NOTIFY_CHANNELS`, `XXFND_NOTIFY_EVENTS`, `XXFND_NOTIFY_RECIPIENT_TYPES`, `XXFND_NOTIFY_RULES`
- packages: `XXFND_NOTIFY_PKG`

## Roles and privileges
Privileges `NOTIFICATIONS.<action>` for VIEW, CREATE, MANAGE (one set for the whole feature, administrators only; VIEW opens the setup pages, CREATE adds, MANAGE changes and deletes; MANAGE also records a received e-mail). Pages 45 and 46 are open to every signed-in user (the record and the application's data security decide what is shown). The earlier `COMMUNICATIONS` privileges are retired (COMMON 145).
Roles at install: Common Administrator (COMMON_ADMIN) holds every privilege of an admin feature (19c); other roles get them from the COMMON console.

## How another application uses it
Step by step for an application: `repos/common/docs/components/communications/app-guide.md`.

1. The application is onboarded (Applications, or its own install with the generic script 00c-onboard-with-common.sql). 2. Its schema gets the grants (SELECT, REFERENCES, EXECUTE - no INSERT, UPDATE or DELETE) and creates synonyms for the COMMON objects (script 00c does both). 3. It registers its rows through the COMMON REGISTER_* routines and changes COMMON data only through COMMON routines (golden rule; no direct SQL). 4. It links to COMMON pages with link type "page in a different application" (`app: COMMON`, same session). 5. Its users get the privileges through roles in the COMMON console.

E-mails: link to COMMON page 46 (`app: COMMON`) for the record (KYC: page 211); `XXFND_NOTIFY_PKG.RECORD_SENT` / `RECORD_RECEIVED` store them (only for the application's own records). Every signed-in user opens the pages (release 87). The record's contacts are offered as recipients when the application registers a contact source (`REGISTER_CONTACT_SOURCE`: a view of its schema with PK1_VALUE, CONTACT_NAME, EMAIL_ADDRESS, SELECT granted to COMMON).
Notifications: the application registers its templates with `XXFND_NOTIFY_PKG.REGISTER_TEMPLATE` (KYC: KYC_ALERT) and sends with `SEND`, `SEND_TO_USERS` or `RAISE_EVENT`.

### Public routines
- `XXFND_NOTIFY_PKG`: COMMON_SETTING, CONTACTS, DELIVER_EMAIL, DELIVER_FUSION, DELIVER_IN_APP, DELIVER_PUSH, EMAIL_ERROR, EVENT_FOR, HAS_PUSH, MARK_ALL_READ, MARK_READ, PREVIEW_MESSAGE, PREVIEW_SUBJECT, RAISE_EVENT, RECORD_OPEN, RECORD_RECEIVED, RECORD_SENT, REGISTER_CONTACT_SOURCE, REGISTER_TEMPLATE, RULE_RECIPIENTS, SEND, SEND_EMAIL, SEND_MESSAGE, SEND_TEST, SEND_TO_USERS, SET_RULE_ENABLED, UNREAD_COUNT, UNREGISTER_APPLICATION, UNREGISTER_CONTACT_SOURCE, UNREGISTER_TEMPLATE, USER_LANGUAGE (registration: REGISTER_CONTACT_SOURCE, REGISTER_TEMPLATE)

## Tests
- in `../../tests/` (whole application)

## Files
See `repos/common/docs/components/communications/technical.md` (generated on every build): pages, database objects, shared components, configuration and tests.
