# COMMON 147 - Replace a document as a dialog

On top of COMMON 146.

| Issue | Change |
|---|---|
| #412 | Page 48 (Document: replace with a new version) is a modal dialog like page 49, so an application can offer Replace inline (KYC #410). Save closes it, Cancel cancels. Page 47 refreshes its list when a dialog it opened closes. Test r85_shared_ui follows. |

| - | The old `apex/` folder (history, 171 MB) is moved to `archive/apex/` (git renames, history kept). Nothing builds from it: the build reads the files `SOURCE-MAP.json` points to under `repos/`, and `apex/...` there are only names. The pipeline's frozen-folder check (`pr_checks.py`) now protects `archive/` and allows this one move. CLAUDE.md points to the new paths; the COMMON issues list is `repos/common/docs/COMMON-ISSUES.md`. The old tools in `repos/tools` (`build_repos.py`, `verify.py`) read `apex/` and no longer run - they are history too. |

No database change.
