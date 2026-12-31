# COMMON 154 - An application registers its help material

On top of COMMON 153. Fixes #446. Needed by the KYC release (help for KYC's pages).

| Change | Where |
|---|---|
| `XXFND_HELP_PKG.REGISTER_MATERIAL`: an application adds its own guide, manual or video link at install; only its own rows; only when the page and kind have none yet | package |
| DB test | `tests/r154_help_register_test.sql` |

No table, page or script change: the package body and spec are in script 43.
