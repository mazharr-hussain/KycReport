# COMMON 139 - Data Tools page

On top of COMMON 138.

| Issue | Change |
|---|---|
| #333 | New page 178 Data Tools (Platform): run an application's registered data tools - purge, sample data - from the COMMON app. Applications register their tools (`XXFND_DATA_TOOL_PKG.REGISTER_TOOL`). A run is checked (privilege Data Tools - Manage, the confirmation text, the setting the tool needs, one run per application), queued and run by a scheduler job; the Runs list keeps who, when, the status and the output. New tables `XXFND_DATA_TOOLS` and `XXFND_DATA_TOOL_RUNS`, new setting Allow sample data (off), messages in the catalogue (script 41g). The purge accepts a run authorised by the page as well as the database user ADMIN. |

Nothing runs until an administrator enables the setting of the tool (Lookups, Data Tools Settings) and an application has registered tools (KYC does in its next release).
