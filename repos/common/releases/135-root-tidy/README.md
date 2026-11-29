# COMMON 135 - repository root tidy-up

File moves only, no application change. On top of COMMON 134.

| Issue | Change |
|---|---|
| I-118 (#306) | The legacy Java (JSF) files left the repository root: `WEB-INF`, `META-INF`, `BackOfficeMaster`, the `*.xhtml` views, `um/`, `charts`, `entity`, `fonts`, `img`, `reports`, `resources`, `template.html` moved to `archive/legacy-java/`; the four old `KYC_*.md` design documents to `archive/docs/legacy-root/`. A root `README.md` says what lives where. |

Left in place: `apex/` (tools and documents still name its paths), `docs/`, `mkdocs.yml`, `requirements.txt` and `scripts/` (business documents and site tooling that `netlify.toml` still names), `netlify.toml`.
