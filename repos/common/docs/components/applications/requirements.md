# Applications - requirements (COMMON)

Functional requirements of the component. Source of truth: this file (changed in the same PR as the code); the
application summary is `repos/common/docs/README.md`.

## Applications

- **Purpose:** one register of every application that uses COMMON.
- **What it does:** IT registers (onboards) each application; defines setup types and levels; shows which applications use COMMON masters; follows the application journey.
- **Why:** COMMON knows each application, its APEX ID and schema, and scopes security, setup and workflow by it.

* **How it works:** onboarding records the application (APEX ID, alias, schema), grants it COMMON objects and switches on the COMMON functions it uses; everything else is scoped by that record.
* **How it's built:** *APEX:* interactive and classic reports, forms, a list, the APEX dictionary (`APEX_APPLICATION_PAGES`). *Custom:* `XXFND_APPLICATION_PKG`, 5 tables, 5 views, onboarding script.

- **DB objects:** *Own:* Tables: XXFND\_APPLICATIONS, XXFND\_APPLICATION\_FUNCTIONS, XXFND\_SETUP\_TYPES, XXFND\_SETUP\_TYPE\_APPS, XXFND\_WORKFLOW\_PROCESSES; Views: XXFND\_ADMIN\_MENU\_V, XXFND\_MODULES\_V, XXFND\_SETUP\_COLUMNS\_V, XXFND\_SETUP\_ROWS\_V, XXFND\_SETUP\_TABLES\_V; Packages: XXFND\_APPLICATION\_PKG; Sequences: XXFND\_APPLICATIONS\_S; Triggers: XXFND\_APPLICATIONS\_ID. *Uses:* XXFND\_FEATURES, XXFND\_PRIVILEGE\_PKG, XXFND\_USERS, XXFND\_WORKFLOW\_PKG.

* **Shared components:** Authorizations: page-create, page-manage, page-submit, page-view; Breadcrumb: breadcrumb; Lists: administration, application-journey; Page groups: administration.

## Application settings (from the former app settings component)

- **Purpose:** the settings of the running application.
- **What it does:** lists and changes the APEX application settings.
- **Why:** settings change from the console, not in App Builder.

* **How it works:** reads and writes the running application's APEX settings.
* **How it's built:** *APEX:* application settings (`APEX_APP_SETTING`), interactive report. *Custom:* `XXFND_APP_SETTING_PKG`.

- **DB objects:** *Own:* Packages: XXFND\_APP\_SETTING\_PKG. *Uses:* XXFND\_APPLICATIONS, XXFND\_APPLICATION\_PKG.

* **Shared components:** App items: G\_ADMIN\_APP; Authorizations: page-manage, page-submit, page-view; Breadcrumb: breadcrumb; Page groups: features.

## Application menu (from the former application menu component)

- **Purpose:** the navigation (side menu and top bar) of every application, managed in one place.
- **What it does:** lists every page of every application once, with its privilege, the menus it is in, the pages that link to it and where it is opened from. Shows and edits the menu of one application.
- **Why:** one place to manage all navigation; each entry shows only to users with the privilege of its page.

* **How it works:** every application registers its menu entries in COMMON; the side menu and top bar are built from that registry and show an entry only when the user holds its page's privilege.
* **How it's built:** *APEX:* interactive reports, dynamic lists, the APEX dictionary. *Custom:* menu registry tables, `XXFND_NAV_PKG`, page catalogue views.

- **DB objects:** *Own:* Tables: XXFND\_APP\_MENU\_ENTRIES, XXFND\_PAGE\_OPENS; Views: XXFND\_NAV\_MENU\_V, XXFND\_PAGE\_LINKS\_V, XXFND\_PAGE\_CATALOGUE\_V; Packages: XXFND\_NAV\_PKG. *Uses:* XXFND\_APPLICATIONS, XXFND\_APPLICATION\_PKG, XXFND\_FEATURES, XXFND\_FEATURE\_PAGES.

* **Shared components:** Authorizations: page-manage, page-submit, page-view; Breadcrumb: breadcrumb; Lists: administration, navigation-menu, navigation-bar; Page groups: administration.

## Menu group page (COMMON 111) (from the former application menu component)

- **Purpose:** one page that opens any menu group of any application and shows what is in it.
- **What it does:** clicking a group in the side menu (or its breadcrumb level) opens page 100 for that group: the group's entries the user may open, as cards; a page opens it, a group opens its own group page. Without a group, page 100 shows the COMMON modules with their state. Works for every application's menu.
- **How it's built:** *APEX:* list region with the Cards template, breadcrumb. *Custom:* `XXFND_APPLICATION_PKG.MENU_URL` links a folder to page 100 (`P100_GROUP`); `XXFND_NAV_MENU_V` gives the entries of a group (ENTRY_CODE / PARENT_CODE) and marks the open group as current.

## Optional features (from the former optional features component)

- **Purpose:** switch optional parts of an application on or off.
- **What it does:** includes or excludes the application's build options named "Feature - ...".
- **Why:** parts of an application change without a new release.

* **How it works:** flips the application's "Feature - ..." build options on or off.
* **How it's built:** *APEX:* build options (`APEX_UTIL.SET_BUILD_OPTION_STATUS`), interactive report. *Custom:* none.

- **DB objects:** *Own:* none. *Uses:* XXFND\_APPLICATIONS, XXFND\_APPLICATION\_PKG, XXFND\_APP\_SETTING\_PKG.

* **Shared components:** App items: G\_ADMIN\_APP; Authorizations: page-manage, page-submit, page-view; Breadcrumb: breadcrumb; Page groups: features.

## Change - Settings of another application (COMMON 123) [app settings]

- APEX changes a setting only inside its own application. A setting of another application opens read-only on Application Setting (page 10023), with a note and an Open button that opens that application, where the setting is changed (I-011).

## Change - Menu group page, RFI lookups (COMMON 111) [application menu]

- Clicking a menu group opens its group page (page 100): the group's entries the user may open, as cards. The breadcrumb's group level opens the same page. Works for every application's menu.
- `RFI_STATUS`, `RFI_RECIPIENT_TYPE` and `RFI_CATEGORY` are shared COMMON lookups.
- The `KYC_USER` scheme is retired; every application uses `APP_USER` (KYC must switch: COMMON-ISSUES C18).
- Fix: the release 109 install of `XXFND_SERVERS_V` failed in SQL Developer (a comment ending with `;`).
- Retention stays a placeholder.

## Change - Feature structure (COMMON 145, #394)

- Application Settings (pages 10022, 10023), Optional Features (10020, 10021) and Application Menu (167 - 169) are part of Applications with pages 160 and 162 - 166; the application setting package moved with them. Page numbers (including the 10020 - 10023 range, which stays) , names and aliases did not change.
- One privilege set (code `APPLICATIONS`, shown as "Applications"; VIEW, CREATE, MANAGE): roles that held the retired `APP_SETTINGS`, `OPTIONAL_FEATURES` or `APPLICATION_MENU` privileges keep the same level (a role that held only Manage gets Manage; there was no Create on settings and optional features). Because it is one set, whoever manages the registered applications also manages the settings, optional features and menus, and the other way round: KYC's System Administrator, which held Application Settings, now also reaches the Applications pages (upgrade script 42/08). An application whose administrators maintained their setup keeps that for the set.
