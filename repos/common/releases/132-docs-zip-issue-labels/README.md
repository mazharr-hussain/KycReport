# COMMON 132 - documentation zips, and findings labelled by application

Pipeline-only change (no application release). On top of COMMON 131.

| Issue | Change |
|---|---|
| I-057 (#213), I-058 (#214) | Step 9.3: SchemaSpy and the readable APEX export both ran in COMMON 131 (122 tables documented), but the step failed with `ls: cannot access docs/*.zip`, so no `common-docs` artifact and nothing on the release. The two zips are now made with Python (`zipfile`, no zip tool), and the folder and each zip's file count and size are printed. The cause of the missing files was not visible in the log; the next full COMMON run shows it. |
| (found while checking) | `checks/issues.py` logged the findings of a KYC PR as COMMON issues (title and label). It now uses the PR's application (`APP`). |

Not testable in this PR: 9.3 and 9.2 run in a full COMMON run (job 9 after the merge), not in a pipeline-only PR.
