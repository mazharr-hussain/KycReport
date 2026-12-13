# COMMON 151 - Add Documents: Category list (PLS-00428) and Add (ORA-20332)

On top of COMMON 150. Fixes #437 and #439.

| Issue | Change |
|---|---|
| #437 | The list of values of P49_CATEGORY_CODE (Add Documents, page 49) began with a comment line (COMMON 149, #423). APEX reads a list-of-values query that starts with a comment as a PL/SQL function body, so the page stopped with "PLS-00428: an INTO clause is expected". The comment is removed (the two default queries of the date items lose theirs too). The routines behind the list (`CATEGORIES_FOR`, `PAGE_ACCESS`, `DATE_CATEGORIES`) are as in COMMON 149. |

| #439 | Pressing Add in the Add Documents dialog stopped with ORA-20332 "You are not allowed to change the documents of this record here" for an ordinary user (on the user's database: page allows Add = N, request visible = N for TEST1). Cause: the checks read setup data of the calling application (the page's attachment registration, the entity registration) under the user's setup scope; inside COMMON a non-administrator sees another application's setup only through a privilege of the running page, so the rows were hidden. `BLOCK_PERMISSION` and `RECORD_VISIBLE` now read the registrations as COMMON (trusted); the record itself is still read under the user's data security, so the user must be able to see the request. `ADD_FILE` / `ADD_TEXT` read the entity, category and storage rules as COMMON too. Documents follow the record: no separate documents privilege. |

## Pipeline check (pr_checks.py)
A list-of-values query that starts with a comment is now a warning, and a PL/SQL expression that starts with EXISTS (COMMON 150, #431) is an error, in step 1.2. Two older LOV queries still start with a comment (page 123 "release 112", page 149); they are listed as existing findings and are fixed in their own release.

No other change. The dialog itself is still opened by no pipeline test (#432).
