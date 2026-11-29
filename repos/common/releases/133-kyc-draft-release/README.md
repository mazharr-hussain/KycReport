# COMMON 133 - a KYC release gets its draft GitHub Release and numbered zip

Pipeline-only change (no application release). On top of COMMON 132.

| Issue | Change |
|---|---|
| I-115 (#300) | A "KYC Release N" PR made its zip only as the run artifact (`..._pr<number>.zip`) and no draft GitHub Release: job 1 read the release number from "COMMON Release N" titles only, so step 9.1a was skipped. It now reads "COMMON|KYC Release N": the zip is `KYC-Compliance-Platform-APEXlang_<N>.zip` and the draft release is `kyc-<N>`, with the notes from `repos/kyc/releases/<N>-*/README.md` (the release folder of the PR's application). |

Not testable in this PR (a pipeline-only PR runs job 1 only). The first KYC release with a database change shows it; KYC 108 (before this change) has its zip only in the run artifact `common-release-zip` of run 46169334973.
