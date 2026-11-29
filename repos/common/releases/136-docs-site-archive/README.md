# COMMON 136 - old docs site moved to archive/

File moves only, no application change. On top of COMMON 135.

| Issue | Change |
|---|---|
| I-119 (#308) | `docs/`, `mkdocs.yml`, `requirements.txt` and `scripts/` (the old root docs site and its export tools) moved to `archive/docs/`. |

`netlify.toml` is unchanged (builds stay skipped); its build line names `requirements.txt` and `mkdocs`, which must be updated before Netlify is switched on again. Left in the root: `apex/`.
