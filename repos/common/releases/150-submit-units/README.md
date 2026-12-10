# COMMON 150 - Submit of an approval unit (answer options)

On top of COMMON 149. Fixes #428, #431 and #432.

| Issue | Change |
|---|---|
| #428 | `XXFND_APPROVAL_PKG.SUBMIT_CHANGE` called `REQUEST` with the row table (e.g. `XXCMP_ANSWER_OPTIONS`) for a table that is approved in units (unit `XXCMP_QUESTIONS`): `REQUEST` finds the registry row by its unit name, so Submit with approval on stopped with ORA-20124 "not under maker-checker control". It now passes the name it was given (the unit, or the table). Tables approved row by row are not affected. |

| #431 | Add Documents (page 49): the conditions of the "No category" region and of the Add button were PL/SQL expressions with `exists (...)`, which PL/SQL does not accept (PLS-00204, seen after importing COMMON 149). They now use the APEX condition types "rows returned" / "no rows returned" with the same query. |

| #432 | Pipeline (I-423): a COMMON PR also tests KYC. Job 1 builds KYC too (step 1.4a) and passes it as the artifact `kyc-dist`; job 7 runs KYC's database tests after COMMON's (7.6, `run.sh kyc-test`); job 8 opens KYC's pages as KYC's test users after COMMON's (8.5, `run.sh kyc-ui`), on the same database. KYC is the version the database holds from its last run; when KYC is not installed on the database (first run: the pipeline's database did not hold it) a notice says so and its tests are skipped (7.6a / 8.5). The next release makes the pipeline install KYC on a COMMON PR. The dry run (`checks/dryrun.sh`) has a scenario for it. Not in this release: browser flows that create transactions through the web (ported from the local test scripts, next release). |

No other change. Found while building KYC 122 (page 162, Question). The approval-on path needs an APEX session, so it is
checked by KYC 122's browser test.
