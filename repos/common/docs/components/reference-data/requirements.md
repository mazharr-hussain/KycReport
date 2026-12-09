# Reference Data - requirements (COMMON)

Functional requirements of the component. Source of truth: this file (changed in the same PR as the code); the
application summary is `repos/common/docs/README.md`.

## Lookups

- **Purpose:** the lists of values used across applications.
- **What it does:** maintains lookup types and their values, with translations and levels.
- **Why:** lists of values are data, maintained from the console.

* **How it works:** LOVs in every application read lookup values through a view, by type, language and application.
* **How it's built:** *APEX:* interactive grid, form, shared LOVs. *Custom:* `XXFND_LOOKUP_PKG`, 2 tables, 1 view.

- **DB objects:** *Own:* Tables: XXFND\_LOOKUP\_TYPES, XXFND\_LOOKUP\_VALUES; Views: XXFND\_LOOKUP\_VALUES\_VL; Packages: XXFND\_LOOKUP\_PKG; Triggers: XXFND\_LOOKUP\_VALUES\_LVL.

* **Shared components:** App items: G\_ADMIN\_APP, G\_ADMIN\_LOCK; Authorizations: page-create, page-manage, page-submit, page-view; Breadcrumb: breadcrumb; LOVs: lov-applications, lov-lookup-types; Lists: administration; Page groups: administration.

## Flexfields (from the former flexfields component)

- **Purpose:** extra fields on a record without a database change.
- **What it does:** maintains value sets, flexfields, contexts and segments, with validation; renders and saves them on any record.
- **Why:** new attributes without new columns or new screens.

* **How it works:** the segments of a record's context are drawn on the page at run time and their values saved in reserved columns.
* **How it's built:** *APEX:* interactive grids, forms, a dynamic content region. *Custom:* `XXFND_DFF_PKG` (renders the fields: the one approved HTML exception), 4 tables, 1 view.

- **DB objects:** *Own:* Tables: XXFND\_DF\_CONTEXTS, XXFND\_DF\_FLEXFIELDS, XXFND\_DF\_SEGMENTS, XXFND\_VALUE\_SETS; Views: XXFND\_DF\_CONTEXTS\_VL; Packages: XXFND\_DFF\_PKG; Triggers: XXFND\_DF\_CONTEXTS\_PROTECT, XXFND\_DF\_FLEXFIELDS\_CHK, XXFND\_DF\_SEGMENTS\_CHK. *Uses:* XXFND\_ATTACHED\_DOCUMENTS, XXFND\_LOOKUP\_PKG, XXFND\_LOOKUP\_TYPES, XXFND\_SETUP\_COLUMNS\_V, XXFND\_SETUP\_TABLES\_V.

* **Shared components:** App items: G\_ADMIN\_APP, G\_ADMIN\_LOCK; Authorizations: page-create, page-manage, page-submit, page-view; Breadcrumb: breadcrumb; LOVs: lov-applications, lov-df-default-type, lov-lookup-types, lov-value-sets, lov-vs-format-type, lov-vs-validation-type; Lists: administration; Page groups: administration.

## Change - Lookup values: an application changes its own; status colours (COMMON 123) [lookups]

- An application changes the meaning, description, tag, colour or Arabic meaning of its own lookup values with `XXFND_LOOKUP_PKG.UPDATE_LOOKUP_VALUE`; another application's values, and COMMON's shared ones, are refused (I-014).
- A lookup value has a Tone (success, warning, danger, info, neutral): the colour of its badge when it is shown as a status. The application sets it when it registers the value (or with UPDATE_LOOKUP_VALUE); screens read it with `LOOKUP_TONE`. Lookup Type (page 102) shows and edits it. `XXFND_UI_PKG.STATUS_TONE` uses it first; its own status codes stay only until the applications set their tones (I-010).

## Change - Feature structure (COMMON 145, #401)

- Lookups, value sets and descriptive flexfields are one feature, Reference Data: pages 101, 102 (lookups) and 150 - 153 (value sets, flexfields), the lookup and flexfield packages, tables, views and triggers, and the shared LOVs (including `jurisdiction`, which KYC's mandatory-document rule uses and which moved here from Retention). No page number, name or alias changed. The written HTML of the flexfield regions in `XXFND_DFF_PKG` stays (the reason is in a comment there).
- One privilege set (code `LOOKUPS`, shown as "Reference Data"; VIEW, CREATE, MANAGE): roles that held the retired `FLEXFIELDS` privileges keep the same level; an application whose administrators maintained the Flexfields setup keeps that for the set (upgrade script 42/06). Because it is one set, a role that held only Lookups now also reaches Value Sets and Flexfields at the same level, and the other way round.
