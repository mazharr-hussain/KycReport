# COMMON 142 - Run log and autonomous bookkeeping for data tools

On top of COMMON 141.

| Issue | Change |
|---|---|
| #375, #370, #372 | New run log in `XXFND_UTIL_PKG` (`LOG`, `LOG_CLEAR`, `LOG_TEXT`). The purge and the Data Tools run use it instead of DBMS_OUTPUT; a tool registered with Data Tools writes its progress with `XXFND_UTIL_PKG.LOG` and the run keeps the text. |
| #375, #371 | Data Tools: the run row (create, running, finished) is kept in autonomous transactions and the tool's own call runs in one autonomous transaction of its own (commit when it ends, rollback when it fails). |

Not changed: the COMMIT / ROLLBACK of `XXFND_PURGE_PKG` (#369) stays by design: an application's purge deletes its own rows and then calls it, and both are kept or rolled back (dry run) together; the reason is in a code comment.

**Note for applications:** a tool that still prints with DBMS_OUTPUT is no longer shown in the run output. KYC's two tools move to the run log in KYC 117.
