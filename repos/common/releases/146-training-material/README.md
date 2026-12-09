# COMMON 146 - Training material of the ten features

On top of COMMON 145.

| Issue | Change |
|---|---|
| #405 | For each of the ten features: `user-guide.md`, `training-manual.md`, `setup-manual.md`, `narration.md`, `subtitles.vtt` and `video.md` in `docs/components/<feature>/`, written by `tools/training_material.py` from the pages' help text, the feature README and requirements. One captioned video per feature (`common-<feature>-training.mp4`, 35 - 83 seconds) from the pictures of the pipeline's full run with "record video" (run 48351195556); the videos are release assets, not git. |

Not in the videos: pages another page opens (dialogs, record pages, public pages) - the browser test cannot open them with data; the video note of each feature lists them. A recording on a database with sample data (`tools/record_user_guide.py`) adds them.

No database or application change.
