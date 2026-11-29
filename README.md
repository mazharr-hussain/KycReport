# KYC and COMMON

| Folder | What it is |
|---|---|
| `repos/common/` | COMMON application (app 135): shared security, setup, workflow. The only place code is changed. |
| `repos/kyc/` | KYC application (app 134). |
| `repos/tools/` | Shared helper scripts. |
| `.github/` | The pipeline (`pipeline.yml`, `control.yml`, `after-merge.yml`, `issues.yml`, `maintenance.yml`) and its actions. |
| `archive/` | Frozen history, never edited: the old Java (JSF) application, the old root design documents and the old root docs site (`archive/docs/`: `docs/`, `mkdocs.yml`, `requirements.txt`, `scripts/`). `netlify.toml` still names `requirements.txt` and `mkdocs` in its build line; builds stay skipped. |
| `apex/` | Frozen history (earlier APEX project root). Some tools and documents still name its paths. |
| `CLAUDE.md` | Working rules. |

Each application keeps its own documents in `repos/<app>/docs/` and its release notes in `repos/<app>/releases/`.
