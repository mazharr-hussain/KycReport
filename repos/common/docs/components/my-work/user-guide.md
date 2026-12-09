# My Work - user guide

**What it is for.** The tasks and notifications of the signed-in user from every application, and the landing page of COMMON for the roles that may see it.

**Who uses it and how.** Page 40 (the task list), 43 (the user's notifications), 143 (answer / review an information request), 144 (configuration change). Page 1 (COMMON Home): opened after sign-in to COMMON by a user who may see it; a start point to the setup screens that user may open.

**Benefit.** One inbox for all applications, and one entry point for IT and delegated administrators.

## Before you start

Privileges `MY_TASKS.<action>` (one set for the whole feature): VIEW and MANAGE, held by every role (each user then acts only on what the data and the task allow); CREATE = see the COMMON Home (page 1 and the post-login redirect), held by the Common Administrator and any role the COMMON console gives it. The earlier `COMMON_HOME` privilege is retired (COMMON 145).

## Step by step

### Home (page 1)

Your open and overdue tasks from every application and your unread notifications (each tile opens the list), and the COMMON modules you may open, each with its state. A module card opens the module and its components. Registered applications are under Platform, Applications.

### My Tasks (page 40)

Your open tasks from every application in one list (approvals, requests for information and other tasks). Open a task to work on it in its own application; you stay signed in. Filter by Application to see one application only.

### Notifications (page 43)

Your notifications from every application: tasks assigned to you, decisions on your requests, reminders, answers to your requests for information. Open one to go to its task or record; it is then marked as read. The bell in the navigation bar shows how many are unread. Push notifications: turn them on for this device (browser or phone) to be told even when the application is closed. What is sent, to whom and on which channel is set up by the administrators (Notification Delivery).

### Information Request (page 143)

A step of the request for information process (workflow RFI): answer the question when it is addressed to you, or - when you raised it - review the answer: resolve it, return it, cancel it, or ask again (the process asks the same person once more). The questions and answers of every round are listed.

### Configuration Change (page 144)

A configuration change waiting for a second person's approval (workflow CONFIG_CHANGE). Approve applies it; Reject sends it back to the person who made it with your reason. The person who made the change cannot approve it.

## More

Video and subtitles: `video.md`, `subtitles.vtt`. For developers of another application: `app-guide.md`.
