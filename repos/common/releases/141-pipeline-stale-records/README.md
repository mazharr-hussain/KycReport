# COMMON 141 - Pipeline: other applications' records after a COMMON fresh install

On top of COMMON 140.

| Issue | Change |
|---|---|
| #374 | Pipeline step 5.0b: when COMMON is installed fresh in the validation database, the records of the other applications (XXCI_<app>_DEPLOYED) are marked DIRTY, because the install removes what they registered in COMMON. Their next run deploys the database in full instead of replacing only the APEX application. |

No application, database or page change.
