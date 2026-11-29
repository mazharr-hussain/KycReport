# COMMON 134 - Unlock Account works on the user page

On top of COMMON 133.

| Issue | Change |
|---|---|
| I-117 (#304) | Unlock Account / Lock on the user page (page 104) failed with "User ORDS_PLSQL_GATEWAY requires ADMIN privilege": `XXFND_USER_PKG.APEX_ACCOUNT` detached the APEX session first, so APEX no longer saw the signed-in administrator. Lock / unlock now run inside the administrator's own session. |

Not changed: Reset Password still runs detached (APEX_UTIL.FETCH_USER is refused inside a session). Its separate "Checksum content error" is not fixed here; it needs the exact steps that cause it.
