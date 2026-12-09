# Communications - user guide

**What it is for.** The e-mails with outside people of a record of any application (send, record a received one, history), and the e-mail and in-app notification templates, delivery rules and log.

**Who uses it and how.** Pages 45 (history of a record) and 46 (E-mail), opened from the application. Pages 109 / 110 (notification templates), 116 (delivery rules: e-mail, in-app, push), 117 (notification log). Page 43 (the user's notifications) is in My Work.

**Benefit.** One e-mail history for every record and one set of notification templates and rules, sent the same way for every application, without e-mail screens in the application.

## Before you start

Privileges `NOTIFICATIONS.<action>` for VIEW, CREATE, MANAGE (one set for the whole feature, administrators only; VIEW opens the setup pages, CREATE adds, MANAGE changes and deletes; MANAGE also records a received e-mail). Pages 45 and 46 are open to every signed-in user (the record and the application's data security decide what is shown). The earlier `COMMUNICATIONS` privileges are retired (COMMON 145).
Roles at install: Common Administrator (COMMON_ADMIN) holds every privilege of an admin feature (19c); other roles get them from the COMMON console.

## Step by step

### Communications (page 45)

The e-mails with outside people of one record of any application (the application opens this page with its application code, entity and key): what was sent and received, newest first. Send an e-mail or record one that was received.

*This page is opened for a record from the application that owns the record.*

### E-mail (page 46)

Send an e-mail about the record (it is kept with the record; when e-mail is switched off it is kept as not sent), or record an e-mail that was received from an outside person. A file can go with it.

*This page is opened for a record from the application that owns the record.*

### Notification Templates (page 109)

The wording of every system e-mail: a subject and a plain-text message per event, in English and Arabic. Wording is plain text; links, formatting and the reading direction come from the layout template XXFND_STANDARD (below: the applications that use it). Open a notification to change its wording, preview it and send a test to yourself.

### Notification Template (page 110)

The wording of a system e-mail: a subject and a plain-text message, in English and in Arabic. The wording is plain text; links, formatting and the reading direction (right to left for Arabic) come from the layout template XXFND_STANDARD, shared with every application. Tokens (#TOKEN#) are replaced when the e-mail is sent. Preview shows the wording as it is sent; Send Test to Me e-mails it to you.

*This page is opened from another page (a dialog); it is not opened from the menu.*

### Notification Delivery (page 116)

How workflow notifications are delivered - all from data, nothing is written into the application: Channels (in the application, e-mail, push, Fusion; switch one on or off), Events (what happens, its wording and the page its link opens), Rules (per event, and optionally per application and process: who is told on which channel) and Who Can Be Told (the queries that find the people). The wording itself is kept on Notification Templates. Every notification made is in the Notification Log.

### Notification Log (page 117)

Every notification made: the event, the person (or the outside address), the channel and what happened to it - sent, skipped with the reason (e.g. e-mail switched off, no device subscribed) or failed with the error.

## More

Video and subtitles: `video.md`, `subtitles.vtt`. For developers of another application: `app-guide.md`.
