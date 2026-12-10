# COMMON 150 - Import of COMMON 148 on a database with stale KYC page registrations

On top of COMMON 148. Fixes #424.

| Issue | Change |
|---|---|
| #424 | New step `42-feature-structure/00a-stale-page-registrations.sql`, run before steps 01 - 09: page registrations of another application (KYC pages 41, 44, 45, 105 - 113, 150 - 153, 180 - 182, 10020 - 10023) on the retired COMMON features are removed. They are stale: these pages are not in the application. They kept the retired features alive, so steps 05 - 09 stopped with ORA-20196 "still used by the application's data" and ORA-20187 "Feature page COMMON / 41 is not registered". COMMON's own page rows are not touched. A re-run deletes nothing. Test r145 checks that none is left. |

No other change.
