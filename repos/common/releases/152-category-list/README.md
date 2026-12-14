# COMMON 152 - Add Documents: Category list item

On top of COMMON 151. Fixes #436, #443 and #444.

| Issue | Change |
|---|---|
| #436 | Add Documents (page 49): the item P49_CATEGORY_CODE is set as in the export of the user's instance where the dialog works (`common_page_49.apx`): a select list with **height 1**; the "Display Null Value" setting is left at its default (the empty value "- Select -" shows). The list query is as in COMMON 151 (list type SQL Query, no comment line). |
| #443 | The manual stopgap on the user's instance (the process "Add the files" wrapped in begin_trusted / end_trusted) shows COMMON 151 did not fix the Add error for an ordinary user. `XXFND_ATTACH_PKG.ASSERT_CHANGE` now asks `RECORD_EXISTS` (the record exists, read as COMMON) instead of `RECORD_VISIBLE` (read under the user's data security); who may add is decided by the calling application, the page registration and the checksum-protected dialog arguments. Opening a document keeps `RECORD_VISIBLE`. Documents follow the record: no per-user restriction on Add. |
| #444 | The dates are optional. `CHECK_CATEGORY_RULES` no longer refuses a file because the expiry date (category that expires) or the issue date (category with a maximum age) is empty; a date that is entered is still checked. Page 49 is the page exported from the user's working instance (`common_page_49.apx`) as it is, with the help texts of the two dates saying "optional"; the help of the category setup says the same. |

Page 49 is the user's export as it is (including the `begin_trusted` / `end_trusted` around the process "Add the files", which the user asked to keep); the Add check in `XXFND_ATTACH_PKG` (#443) no longer needs it.

## Pipeline (#432)
A COMMON PR is now validated against KYC too: new job 6k (`db/run.sh kyc-install`) installs KYC fresh on the pipeline database on top of this COMMON version; job 7 then runs KYC's database tests (7.6) and job 8 opens KYC's pages as KYC's test users (8.5). Clicking and filling flows through the web (transactions as admin and ordinary users) are the next step of #432.
