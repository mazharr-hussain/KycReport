# COMMON 153 - Reply to an information request

On top of COMMON 152. Fixes #434. Part of the business feedback on the request flow; the KYC parts (#433, #435) follow in the KYC release.

| Change | Where |
|---|---|
| Screen order: Information Needed, Add Documents, Your Reply, then the request details | page 143 |
| Button "Reply to Information / Documents Request"; after it "Your response was submitted." and Home | page 143 |
| A request for a missing document needs at least one document added in this round (ORA-20512, plain message) | `XXFND_RFI_PKG.RESPOND` |
| Remove-document confirmation and message in plain words | page 47 |

Not in this release (KYC): the action name on the KYC request ("Additional Documents Requested" -> "Upload Additional Documents" / "Add / Update Documents"), the request flow and the Documents tab.

## In-app help from stored material (#173) and training material (#169)

| Change | Where |
|---|---|
| New table `XXFND_HELP_MATERIAL` and package `XXFND_HELP_PKG` (add / change / delete material; Platform - Manage) | script 43 |
| **Help** entry in the navigation bar (COMMON's own; each application registers it once, COMMON page 187) opens the guide, manual and video of the page the user is on | page 187 |
| **Help Material** screen to add or change material - new training material needs no application release | pages 188, 189 (Platform) |
| First material: the user guide of every COMMON page, generated from `docs/components/*/user-guide.md` (`tools/help_seed.py`; only pages without a guide get one) | script 43 / 02 |
| User guides brought up to date for the screens of COMMON 108-113: Users (lock / unlock), Integration Purpose (catalog service), Modules (page 100) | `docs/components` |

Not in this release: the videos (they need recordings from a live server and the voice sample; once made, they are only a link added on the Help Material screen) and the manuals of the pages. KYC's Help entry and material come with the KYC release.

## Pipeline: training material made by the pipeline (#169, #186)
Job 9 (full validation of a COMMON release) makes the training material from the pictures the browser test (job 8) already takes - no extra recording and no manual step:
- 9.1b `tools/training_material.py` builds, per component, the video (one scene per page, with captions), the user guide, the training manual, the setup manual, the narration and the subtitles. Page 100 (Modules) is included.
- The documents are carried into the PR by 9.2a (`docs/components`); the videos are never in git: 9.1c uploads them to the release `training-videos` as `common-<component>-training.mp4` (a newer release replaces them).
- The Help entry links to those videos (seeded VIDEO rows in script 43; a link works once the release has run).
- Voice-over: the narration is a script; an audio track needs the voice sample and comes later.

## Pipeline: KYC is tested on every COMMON release (#432)
A COMMON release is validated against KYC too: job 6k installs KYC fresh on the pipeline database on top of this COMMON version; job 7 runs KYC's database tests (7.6); job 8k, after job 7, opens KYC's pages as KYC's test users (8.5). KYC is installed fresh each time (not kept and re-registered): its tests use up the data they start from, and COMMON's removal takes KYC's rows in COMMON with it. Job 8k is its own job because job 7's KYC fixture sets the test users' passwords again, which locked a user out of the browser test when both ran together.
