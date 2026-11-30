# COMMON 137 - Data purge package

On top of COMMON 136.

| Issue | Change |
|---|---|
| I-125 | New package `XXFND_PURGE_PKG` (script 41e): deletes one application's transaction data held by COMMON; dry run by default; ADMIN only with a confirm text. Called by the application's purge package (KYC, a later release). Tested by hand in SQL Workshop before this release. |

No screen, table or setup change. Extra safeguards (an "Allow data purge" setting, message catalogue) follow after the manual tests.
