# COMMON 138 - the pipeline merges the carried commit without a second run

On top of COMMON 137.

| Issue | Change |
|---|---|
| #339 | Step 9.2a adds the generated files to the PR as one commit. That commit now says `[skip ci]`, so no second pipeline run starts; the finalize job records the required check "9 Finalize the PR" on it (a GitHub Actions check, made with the workflow token; the commit holds only generated files and its parent passed every job) and step 9.2b merges that commit. Before, the pipeline ran a second time on it (10-15 minutes of waiting per release). If the workflow token cannot create checks (probe in 9.2a), the commit has no `[skip ci]` and the second run happens as before. |

Pipeline files only (`.github/workflows/pipeline.yml`, `repos/common/deployment/release/carry.sh`): no database, application or screen change.
