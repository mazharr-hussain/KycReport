# COMMON 143 - /pipeline start-from works

On top of COMMON 142.

| Issue | Change |
|---|---|
| #382 | `control.yml` job 2 (Start-from) has `pull-requests: write` so it can change the start-from label of the PR and re-run it (it failed with "Resource not accessible by integration" before). |

Workflow file only; no application change.
