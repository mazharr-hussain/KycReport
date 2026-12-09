# Communications - setup manual

## Installation requirements

COMMON (application 135) is installed in schema XXFUSION in the install order of `db/manifest.json` (prerequisites check 00a first; 00b stops an install in the wrong schema). APEX e-mail (SMTP) for e-mail; settings MAIL_FROM and MAIL_FOOTER of COMMON.

## Roles and privileges

Privileges `NOTIFICATIONS.<action>` for VIEW, CREATE, MANAGE (one set for the whole feature, administrators only; VIEW opens the setup pages, CREATE adds, MANAGE changes and deletes; MANAGE also records a received e-mail). Pages 45 and 46 are open to every signed-in user (the record and the application's data security decide what is shown). The earlier `COMMUNICATIONS` privileges are retired (COMMON 145).
Roles at install: Common Administrator (COMMON_ADMIN) holds every privilege of an admin feature (19c); other roles get them from the COMMON console.

## Pages

- 45 Communications
- 46 E-mail
- 109 Notification Templates
- 110 Notification Template
- 116 Notification Delivery
- 117 Notification Log

## Database objects

- tables: `XXFND_COMMUNICATIONS`, `XXFND_NOTIFICATION_TEMPLATES`, `XXFND_NOTIFICATIONS`, `XXFND_NOTIFY_CHANNELS`, `XXFND_NOTIFY_EVENTS`, `XXFND_NOTIFY_RECIPIENT_TYPES`, `XXFND_NOTIFY_RULES`
- packages: `XXFND_NOTIFY_PKG`

## Connecting an application

See `app-guide.md` (what to register and how to link to the pages).
