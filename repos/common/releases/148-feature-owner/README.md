# COMMON 148 - Import of COMMON 147 on a database with features owned by KYC

On top of COMMON 147.

| Issue | Change |
|---|---|
| #415 | New first step `42-feature-structure/00-features-belong-to-common.sql`: the COMMON features the restructure touches are given back to COMMON before steps 01 - 09 run. On a database where KYC once registered the same feature codes (MY_TASKS, AUDIT_LOG, FLEXFIELDS, ...) the import of COMMON 147 stopped with ORA-20186 "Feature ... belongs to application KYC". Nothing of KYC changes. Test r145 checks the owner. |

No other change.
