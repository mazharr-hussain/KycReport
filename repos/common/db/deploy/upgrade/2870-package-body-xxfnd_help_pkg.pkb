--------------------------------------------------------------------------------
-- XXFND_HELP_PKG body (release 153, #173). See the specification.
--------------------------------------------------------------------------------
create or replace package body xxfnd_help_pkg as

    procedure assert_manage is
    begin
        if xxfnd_privilege_pkg.has_privilege_yn('PLATFORM_ACTIVITY', 'MANAGE') <> 'Y' then
            raise_application_error(-20930, 'You may not change the help material (privilege Platform - Manage).');
        end if;
    end assert_manage;

    procedure check_material(p_kind in varchar2, p_title in varchar2, p_content in varchar2, p_video_url in varchar2,
                             p_has_file in boolean default false) is
    begin
        if p_kind not in ('GUIDE', 'MANUAL', 'VIDEO') then
            raise_application_error(-20932, 'The kind is Guide, Manual or Video.');
        end if;
        if trim(p_title) is null then
            raise_application_error(-20933, 'Enter a title.');
        end if;
        if p_kind = 'VIDEO' and trim(p_video_url) is null and not p_has_file then
            raise_application_error(-20934, 'A video needs a link or a file.');
        end if;
        if p_kind <> 'VIDEO' and trim(p_content) is null then
            raise_application_error(-20935, 'A guide or a manual needs text.');
        end if;
    end check_material;

    -- release 155 (#452): the file the user uploaded in the page (APEX temporary files) becomes the video's file
    procedure attach_video(p_help_id in number, p_temp_file in varchar2) is
        l_blob blob;
        l_name varchar2(400);
        l_mime varchar2(255);
        l_size number;
    begin
        begin
            select blob_content, filename, mime_type
              into l_blob, l_name, l_mime
              from apex_application_temp_files
             where name = p_temp_file;
        exception
            when no_data_found then
                raise_application_error(-20938, 'The uploaded video was not found. Select the file again.');
        end;
        l_size := dbms_lob.getlength(l_blob);
        if lower(nvl(l_mime, '-')) not like 'video/%' then
            raise_application_error(-20939, 'The file is not a video (' || nvl(l_mime, 'unknown type') || '). Choose an MP4 or WebM file.');
        end if;
        if l_size > c_max_video_bytes then
            raise_application_error(-20940, 'The video is too large (' || round(l_size / 1048576) || ' MB; at most '
                                    || round(c_max_video_bytes / 1048576) || ' MB).');
        end if;
        update xxfnd_help_material
           set video_file = l_blob, video_file_name = substr(l_name, 1, 400), video_mime_type = l_mime, video_file_size = l_size
         where help_id = p_help_id;
    end attach_video;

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
                           p_remove_file      in varchar2 default 'N') return number is
        l_app  xxfnd_applications.application_code%type := upper(trim(p_application_code));
        l_has  pls_integer := 0;
        l_kind varchar2(20) := upper(trim(p_material_kind));
        l_n    pls_integer;
        l_id   number := p_help_id;
    begin
        assert_manage;
        select count(*) into l_n from xxfnd_applications where application_code = l_app;
        if l_n = 0 then
            raise_application_error(-20931, 'Choose a registered application.');
        end if;
        if l_id is not null and p_video_temp_file is null and nvl(p_remove_file, 'N') <> 'Y' then
            select count(*) into l_has from xxfnd_help_material where help_id = l_id and video_file_size is not null;
        end if;
        check_material(l_kind, p_title, p_content, p_video_url, p_video_temp_file is not null or l_has > 0);
        if l_id is null then
            insert into xxfnd_help_material (application_code, page_id, material_kind, title, content, video_url,
                                             display_sequence, enabled_flag)
            values (l_app, nvl(p_page_id, 0), l_kind, trim(p_title),
                    case when l_kind <> 'VIDEO' then p_content end, case when l_kind = 'VIDEO' then trim(p_video_url) end,
                    nvl(p_display_sequence, 10), nvl(p_enabled_flag, 'Y'))
            returning help_id into l_id;
        else
            update xxfnd_help_material
               set application_code = l_app, page_id = nvl(p_page_id, 0), material_kind = l_kind, title = trim(p_title),
                   content = case when l_kind <> 'VIDEO' then p_content end,
                   video_url = case when l_kind = 'VIDEO' then trim(p_video_url) end,
                   display_sequence = nvl(p_display_sequence, 10), enabled_flag = nvl(p_enabled_flag, 'Y')
             where help_id = l_id;
            if sql%rowcount = 0 then
                raise_application_error(-20936, 'This help material no longer exists.');
            end if;
        end if;
        -- release 155 (#452): the uploaded file (a video only); another kind keeps no file
        if l_kind <> 'VIDEO' or nvl(p_remove_file, 'N') = 'Y' then
            update xxfnd_help_material
               set video_file = null, video_file_name = null, video_mime_type = null, video_file_size = null
             where help_id = l_id;
        end if;
        if l_kind = 'VIDEO' and p_video_temp_file is not null then
            attach_video(l_id, p_video_temp_file);
        end if;
        return l_id;
    exception
        when dup_val_on_index then
            raise_application_error(-20937, 'This application, page, kind and title already have help material. Change the title or edit that one.');
    end save_material;

    -- release 154 (#448): an application adds its own help material when it is installed (no user session, so no privilege check:
    -- REGISTERED_CODE lets the caller change only its own application's rows, as every registration routine does). Adds the material
    -- of a page and kind only when there is none yet: what an administrator changed or added on the Help Material screen is kept.
    procedure register_material(p_application_code in varchar2,
                                p_page_id          in number,
                                p_material_kind    in varchar2,
                                p_title            in varchar2,
                                p_content          in varchar2 default null,
                                p_video_url        in varchar2 default null,
                                p_display_sequence in number   default 10) is
        l_app  xxfnd_applications.application_code%type := xxfnd_application_pkg.registered_code(p_application_code);
        l_kind varchar2(20) := upper(trim(p_material_kind));
    begin
        check_material(l_kind, p_title, p_content, p_video_url);
        insert into xxfnd_help_material (application_code, page_id, material_kind, title, content, video_url, display_sequence)
        select l_app, nvl(p_page_id, 0), l_kind, trim(p_title),
               case when l_kind <> 'VIDEO' then p_content end, case when l_kind = 'VIDEO' then trim(p_video_url) end,
               nvl(p_display_sequence, 10)
          from dual
         where not exists (select 1 from xxfnd_help_material
                            where application_code = l_app and page_id = nvl(p_page_id, 0) and material_kind = l_kind);
    end register_material;

    procedure download_video(p_help_id in number) is
        l_blob blob;
        l_name xxfnd_help_material.video_file_name%type;
        l_mime xxfnd_help_material.video_mime_type%type;
    begin
        begin
            select video_file, video_file_name, video_mime_type
              into l_blob, l_name, l_mime
              from xxfnd_help_material
             where help_id = p_help_id and enabled_flag = 'Y' and material_kind = 'VIDEO' and video_file_size is not null;
        exception
            when no_data_found then
                raise_application_error(-20941, 'This video is not available.');
        end;
        apex_http.download(p_blob => l_blob, p_content_type => nvl(l_mime, 'video/mp4'), p_filename => l_name, p_is_inline => true);
    end download_video;

    procedure delete_material(p_help_id in number) is
    begin
        assert_manage;
        delete from xxfnd_help_material where help_id = p_help_id;
        if sql%rowcount = 0 then
            raise_application_error(-20936, 'This help material no longer exists.');
        end if;
    end delete_material;

    function application_code(p_apex_application_id in number) return varchar2 is
        l_code xxfnd_applications.application_code%type;
    begin
        select max(application_code) into l_code from xxfnd_applications where apex_application_id = p_apex_application_id;
        return l_code;
    end application_code;

end xxfnd_help_pkg;
/
