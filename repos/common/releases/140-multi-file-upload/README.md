# COMMON 140 - Upload several files at once

On top of COMMON 139.

| Issue | Change |
|---|---|
| #363 | New `XXFND_ATTACH_PKG.ADD_FILES`: adds several files (the colon-separated value of an APEX multi-file browse item) to a record in one call, one document per file; if one file is refused none is added. Used by KYC for the inline upload. |

No table, page or setting changes.
