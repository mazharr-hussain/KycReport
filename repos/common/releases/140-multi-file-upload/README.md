# COMMON 140 - Upload several files at once

On top of COMMON 139.

| Issue | Change |
|---|---|
| #363 | New `XXFND_ATTACH_PKG.ADD_FILES`: adds several files (the colon-separated value of an APEX multi-file browse item) to a record in one call, one document per file; if one file is refused none is added. Used by KYC for the inline upload. |

No table, page or setting changes.

| Issue | Change |
|---|---|
| #359, #363 | New dialog page 49 Add Documents: any application opens it as a modal dialog over its own page (the same parameters as page 47: alias, source page, region, entity, key). The user picks a category and several files (and optional dates), they are kept in one step with `ADD_FILES`, the dialog closes and the calling page refreshes its documents - no page change. Who may add is the calling page's attachment registration (as on page 47). The category and file rules apply to every file. |

How an application opens it: a link to COMMON page 49 as a dialog (`apex_page.get_url(p_application => 'COMMON', p_page => 49, p_items => 'P49_APP_ALIAS,P49_SOURCE_PAGE,P49_SOURCE_REGION,P49_ENTITY_NAME,P49_PK1_VALUE', ...)`) and refresh its documents region on `apexafterclosedialog`.
