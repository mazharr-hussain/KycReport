--------------------------------------------------------------------------------
-- XXFND_DATA_TOOL_PKG - the Data Tools component of Platform (release 139, #333). COMMON only (XXFUSION).
--   An application registers its data tools (purge, sample data) with REGISTER_TOOL; the Data Tools page (178) queues
--   a run with QUEUE_RUN (privilege DATA_TOOLS.MANAGE, the confirm text, the setting the tool needs, one run at a time
--   per application); a scheduler job runs it (EXECUTE_RUN) outside the page's session, and the output of the tool is
--   kept with the run. COMMON never names an application's package: the call block is the application's own data.
--------------------------------------------------------------------------------
create or replace package xxfnd_data_tool_pkg authid definer as
    -- Y only inside EXECUTE_RUN (an authorised run from the Data Tools page): the application's tool accepts it instead of
    -- a session of the database user ADMIN. Nobody else can set it.
    function authorised_run_yn return varchar2;

    -- Y when the setting (a value of the lookup XXFND_DATA_TOOLS, for example ALLOW_DATA_PURGE) is enabled.
    function setting_enabled_yn(p_setting_code in varchar2) return varchar2;

    -- The application adds or updates its tool. P_CALL_BLOCK is a PL/SQL block with :confirm, :dry_run and :options
    -- (replaced by the checked values); P_CONFIRM_TEXT is what the administrator types; P_SETTING_CODE the setting
    -- that must be enabled (or null).
    procedure register_tool(p_application_code   in varchar2,
                            p_tool_code          in varchar2,
                            p_tool_name          in varchar2,
                            p_call_block         in varchar2,
                            p_confirm_text       in varchar2,
                            p_description        in varchar2 default null,
                            p_setting_code       in varchar2 default null,
                            p_dry_run_supported  in varchar2 default 'N',
                            p_options_label      in varchar2 default null,
                            p_display_sequence   in number   default 10);

    -- Queues a run of the tool and starts its job; returns the run id. Refused without the privilege, with a wrong
    -- confirm text, with the setting off, or while another run of the application is queued or running.
    function queue_run(p_application_code in varchar2,
                       p_tool_code        in varchar2,
                       p_dry_run          in varchar2 default 'Y',
                       p_options          in varchar2 default null,
                       p_confirm          in varchar2 default null) return number;

    -- The job: runs a queued run and keeps its status and output.
    procedure execute_run(p_run_id in number);
end xxfnd_data_tool_pkg;
/
