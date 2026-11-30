# COMMON 137 - Data purge package

On top of COMMON 136.

| Issue | Change |
|---|---|
| I-125 | New package `XXFND_PURGE_PKG` (script 41e): deletes one application's transaction data held by COMMON; dry run by default; ADMIN only with a confirm text. Called by the application's purge package (KYC, a later release). Tested by hand in SQL Workshop before this release. Guards: ADMIN only, the confirm text, and the setting Allow data purge (lookup `XXFND_DATA_TOOLS`, off by default; script 41f); messages in the catalogue. |

No screen, table or setup change. The Data Tools page to run it from COMMON is #333 (later).
