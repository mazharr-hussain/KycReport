# Applications - user guide

**What it is for.** Registered applications, the common functions switched on for each, their setup, the application settings and optional features of each, and the navigation (menu) of every application.

**Who uses it and how.** IT registers (onboards) every application here (pages 160, 166), defines setup types and levels (162, 163), sees which applications subscribe to COMMON masters (164) and follows the application journey (165). Pages 10022 / 10023 list and change the APEX application settings of the running application; 10020 / 10021 include or exclude an application's build options named "Feature - ..."; 167 / 168 the menu of one application and 169 every page of every application (privilege, In Menus Of, Linked From, Opened From). Release 106: access to COMMON screens comes from the privileges of the application's roles (no "managed in the application").

**Benefit.** One register of every application: COMMON knows each application, its APEX ID and schema, and grants and scopes everything (security, setup, workflow) by it.

## Before you start

Privileges `APPLICATIONS.<action>` for VIEW, CREATE, MANAGE (one set for the whole feature: pages 160, 162 - 169 and 10020 - 10023). The earlier `APP_SETTINGS`, `OPTIONAL_FEATURES` and `APPLICATION_MENU` privileges are retired (COMMON 145).
Roles at install: Common Administrator (COMMON_ADMIN) holds every privilege of an admin feature (19c); other roles get them from the COMMON console.

## Step by step

### Modules (page 100)

The menu group page (release 111). Without a group it shows every COMMON module you may open, with its state (for example inactive endpoints or e-mail switched off). With a group (chosen in the menu, the breadcrumb or a card) it shows the entries of that group you may open, in the menu of the application you work in: a page opens it, a group opens its own group page.

### Applications (page 160)

The applications that use the common setup. Open one to review it section by section (roles, users, shared functions, setup types, processes, notifications, document storage, integrations); Register Application starts the guided journey for an APEX application of this workspace that is not registered yet.

### Setup Types (page 162)

The level each kind of setup is kept at - the workspace (all applications), an application, or either - and the applications it may be kept for.

### Setup Type (page 163)

The level this kind of setup is kept at and the applications it may be kept for.

*This page is opened from another page (a dialog); it is not opened from the menu.*

### Subscriptions (page 164)

The shared components built once in COMMON (the masters: authorizations, authentication, lists, lists of values, templates) and the applications that subscribe to them. "Publish needed" means the master was changed after its last Publish: open the component in App Builder (Shared Components) and press Publish, so every subscriber gets the change.

### Application Journey (page 165)

Registers an APEX application of this workspace for the common setup, or changes a registered one, step by step: 1 Application, 2 Roles, 3 Users, 4 Shared functions, 5 Setup types, 6 Processes, 7 Notifications, 8 Document storage, 9 Integrations, 10 Review. Previous and Next move between the steps. Register (new application): nothing is saved before the Review step; Register then registers the application (grants, APEX ID, standard rows, the administrator role) with the choices of the steps. Roles, users, setup types, storage and integrations are added on their own screens once the application is registered. Edit (registered application): each step opens the screen that keeps that setup and saves it there; Save on the Application, Shared functions and Review steps saves those choices.

### Application (page 166)

One registered application, section by section, in the order of the registration journey: Application, Roles, Users, Shared functions, Setup types, Processes, Notifications, Document storage and Integrations. The menu on the left shows the state of each section and jumps to it. Edit opens the journey at the first step (each section's Edit opens its own step); Add, Edit and Remove inside a section open the screen that keeps that setup (Role, Assign, Setup Type, Storage, Purpose). Disable keeps the application with its data but stops it being chosen on the setup screens. Delete is offered only for a disabled application that no data refers to; otherwise the reason is shown.

### Application Menu (page 167)

The menu of an application, kept in COMMON (as an EBS / Fusion menu): folders and the pages they open, in order. The application shows it as its navigation menu, and COMMON shows it on its shared pages used from the application, so the menu does not change. Who sees an entry follows the privileges: the entry's privilege (View), else the privilege of the page it opens (View) - a COMMON page too, from any application; a folder shows when one of its entries shows. Entries the application or COMMON added are hidden rather than deleted. Release 106: a tab of Application Menu (Reference Data); All Pages lists every page of every application with who uses it.

### Menu Entry (page 168)

An entry of the application's menu - a folder or the page it opens - with its place in the menu. Leave Shown To empty to use the privilege of the page itself.

*This page is opened from another page (a dialog); it is not opened from the menu.*

### Application Menu (page 169)

Every page of every registered application, once, under the application it belongs to, with the privilege that opens it and who uses it: - In Own Menu: the page is in its application's menu. - In Menus Of: the other applications whose menu has the page (a COMMON page used by an application). - Linked From: the pages whose buttons, branches, report or list links open it (from the APEX definitions). - Opened From: the pages of other applications users really opened it from (recorded, with how often and when). Open a page to change its application's menu (Menu by Application).

### Optional Features (page 10020)

Switch optional application features on or off without redeploying.

### Optional Feature (page 10021)

Include shows the feature; Exclude hides it everywhere.

*This page is opened from another page (a dialog); it is not opened from the menu.*

### Application Settings (page 10022)

Values the application reads at run time (sender address, Fusion connection). Changing them needs no deployment.

### Application Setting (page 10023)

The value is kept when the application is upgraded.

*This page is opened from another page (a dialog); it is not opened from the menu.*

## More

Video and subtitles: `video.md`, `subtitles.vtt`. For developers of another application: `app-guide.md`.
