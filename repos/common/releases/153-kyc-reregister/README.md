# COMMON 153 - Pipeline: KYC is re-registered, not reinstalled

On top of COMMON 152. Fixes #445. Pipeline only - no application or database change.

The pipeline database holds the last release of every application. A COMMON PR removes COMMON (steps 5.1 / 6.1), which also removes KYC's registration in COMMON. Job 6k (`db/run.sh kyc-install`) now:

| KYC on the database? | What job 6k does |
|---|---|
| Yes | Grants, prerequisite registration (ONBOARD_SELF), then KYC's own idempotent upgrade scripts register its setup in COMMON again; KYC's tables, data and APEX application stay. |
| No | Installs it as before (remove, install, test data). |

Then jobs 7 and 8 test KYC. Checked by the dry run (`checks/dryrun.sh`: both paths).
