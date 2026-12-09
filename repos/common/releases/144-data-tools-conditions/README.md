# COMMON 144 - Data Tools page error

On top of COMMON 143.

| Issue | Change |
|---|---|
| #387 | Page 178 Data Tools: the conditions of the Dry run and Options items used EXISTS inside a PL/SQL expression, which is not valid (PLS-00204), so the page failed as soon as an application and tool were chosen. They are now SQL "rows returned" conditions. |

| #384, #385, #386 | Logged by the pipeline from a run that still saw the code before COMMON 142 (DBMS_OUTPUT and COMMIT / ROLLBACK in the purge and Data Tools packages). COMMON 142 already fixed them: the packages write to the run log and the run bookkeeping is autonomous. Closed here. The purge COMMIT / ROLLBACK (#369) stays by design. |

No database change.
