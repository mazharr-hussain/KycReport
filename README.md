# KYC and COMMON

| Folder | What it is |
|---|---|
| `repos/common/` | COMMON application (app 135): shared security, setup, workflow. The only place code is changed. |
| `repos/kyc/` | KYC application (app 134). |
| `repos/tools/` | Shared helper scripts. |
| `.github/` | The pipeline (`pipeline.yml`, `control.yml`, `after-merge.yml`, `issues.yml`, `maintenance.yml`) and its actions. |
| `archive/` | Frozen history, never edited: the old Java (JSF) application and the old root design documents. |
| `apex/` | Frozen history (earlier APEX project root). Some tools and documents still name its paths. |
| `docs/`, `mkdocs.yml`, `requirements.txt`, `scripts/` | The older business-process documents and their site tooling. `netlify.toml` still points at them; builds stay skipped. |
| `CLAUDE.md` | Working rules. |

Each application keeps its own documents in `repos/<app>/docs/` and its release notes in `repos/<app>/releases/`.
