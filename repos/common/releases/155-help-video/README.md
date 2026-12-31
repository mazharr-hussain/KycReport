# COMMON 155 - Training videos kept in the database

On top of COMMON 154. Fixes #452.

| Change | Where |
|---|---|
| A help **video** can be the uploaded file, kept in the database (columns `VIDEO_FILE`, `VIDEO_FILE_NAME`, `VIDEO_MIME_TYPE`, `VIDEO_FILE_SIZE`; a video needs a link or a file) | script 44 / 01 |
| The GitHub links COMMON 153 seeded are switched off, not deleted (an administrator's own link is kept; the rows can be deleted on the Help Material screen) | script 44 / 02 |
| `XXFND_HELP_PKG`: the upload is checked (a video, at most 500 MB) and saved with the material; `DOWNLOAD_VIDEO` streams it to any signed-in user | package |
| Help Material form (189): **Video file** upload, the stored file and **Remove the stored video**; the list (188) shows the file | pages 188, 189 |
| Help page (187): the video plays in the page (HTML5 player) | page 187 |

How to use: download the training videos of a release run (the files `common-<component>-training.mp4`, step 9.1c), then on **Help Material** (Platform) add a material of kind **Video** for a page, choose the file, Save. Videos are large: the form accepts MP4 or WebM up to 500 MB each.

Limit: the player streams the whole file (no seeking inside a video that has not loaded yet).
