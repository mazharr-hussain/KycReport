# My Work - guide for another application

How an application (KYC is the example) uses the COMMON feature **My Work**. COMMON data is changed only through the COMMON routines named here, never with INSERT, UPDATE or DELETE. Your schema has SELECT, REFERENCES and EXECUTE on COMMON objects only (script 00c). Every registration adds what is missing and keeps what an administrator changed, so a re-run does nothing; a row of another application is refused (ORA-20186). Run registrations in your install script, after COMMON.

## 1. Show your users their tasks
Add the menu entry `MY_TASKS` (`XXFND_APP_MENU_V`) or link to COMMON page **40** (`app: COMMON`). The tasks of every workflow you start through COMMON (see Workflow) appear by themselves, with the user's notifications on page 43. A user sees only their own tasks. Every signed-in user may open pages 40 and 43; do not build an inbox of your own.

## 2. Task pages
The answer page of an information request (143) and the approval page of a configuration change (144) are COMMON pages opened from the task; your application does nothing for them.

## 3. COMMON Home
Page 1 is the COMMON start page for administrators. A user who may not see it (no privilege `MY_TASKS.CREATE`, "See the COMMON Home") is sent after sign-in to the home of their own application (the home link of your application) or to My Tasks. Set your application's home link correctly; give `MY_TASKS.CREATE` only to your administrators.

## 4. Privileges
`MY_TASKS.VIEW` and `MY_TASKS.MANAGE` are held by every role automatically (new roles get them through the role trigger). Nothing to grant.
