--------------------------------------------------------------------------------
-- XXFND_HELP_PKG - the help material of the screens (release 153, #173). COMMON only (XXFUSION).
--   The Help entry of the navigation bar (every application) opens page 187 with the application and page the user is on;
--   the material is read from XXFND_HELP_MATERIAL (anyone signed in). It is changed on the Help Material screen (188 / 189,
--   privilege PLATFORM_ACTIVITY.MANAGE) through these routines: new or changed material needs no application release.
--------------------------------------------------------------------------------
create or replace package xxfnd_help_pkg authid definer as
    -- Adds (P_HELP_ID null) or changes one piece of material; returns its id. A GUIDE or MANUAL needs text, a VIDEO a link.
    function save_material(p_help_id          in number,
                           p_application_code in varchar2,
                           p_page_id          in number,
                           p_material_kind    in varchar2,
                           p_title            in varchar2,
                           p_content          in varchar2,
                           p_video_url        in varchar2,
                           p_display_sequence in number,
                           p_enabled_flag     in varchar2,
                           p_video_temp_file  in varchar2 default null,
                           p_remove_file      in varchar2 default 'N') return number;

    -- Release 155 (#452): a VIDEO can hold the uploaded file (kept in the database, played from there). P_VIDEO_TEMP_FILE is the name of
    -- the file the user uploaded in the page (APEX temporary files; must be a video, at most C_MAX_VIDEO_BYTES); P_REMOVE_FILE = 'Y'
    -- takes the stored file away. A VIDEO needs a link or a file.
    c_max_video_bytes constant number := 524288000;   -- 500 MB

    -- Streams the file of a video (any signed-in user: the help is readable by everyone). Called by the Help page (187).
    procedure download_video(p_help_id in number);

    procedure delete_material(p_help_id in number);

    -- An application adds its own help material when it is installed (release 154). Only that application's rows; adds the material of a
    -- page and kind only when there is none yet (an administrator's changes are kept). P_PAGE_ID 0 = the whole application.
    procedure register_material(p_application_code in varchar2,
                                p_page_id          in number,
                                p_material_kind    in varchar2,
                                p_title            in varchar2,
                                p_content          in varchar2 default null,
                                p_video_url        in varchar2 default null,
                                p_display_sequence in number   default 10);

    -- The application (its code) of an APEX application id, for the Help link of any application.
    function application_code(p_apex_application_id in number) return varchar2;
end xxfnd_help_pkg;
/
