# KYC 109 - a KYC release makes its draft GitHub Release and zip

On top of KYC 108 (and COMMON 133). A check, not a feature: nothing changes for the users.

| Issue | Change |
|---|---|
| I-116 (#302) | A comment-only edit in `XXCMP_REQUEST_PKG` (spec), so the pipeline runs for KYC and, with COMMON 133 (#300), makes the draft release `kyc-109` with `KYC-Compliance-Platform-APEXlang_109.zip` and these notes. |

## Database
No table, column or seed change. The package is recompiled.

## Tests
None added: the existing KYC tests run in job 7.

- Test fix: `tests/r76_kyc_test.sql` compares approval rows before and after the submit (old COMMON rows can share a request id after a rebuilt KYC schema).
