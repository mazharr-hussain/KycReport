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

    function save_material(p_help_id          in number,
                           p_application_code in varchar2,
                           p_page_id          in number,
                           p_material_kind    in varchar2,
                           p_title            in varchar2,
                           p_content          in varchar2,
                           p_video_url        in varchar2,
                           p_display_sequence in number,
                           p_enabled_flag     in varchar2) return number is
        l_app  xxfnd_applications.application_code%type := upper(trim(p_application_code));
        l_kind varchar2(20) := upper(trim(p_material_kind));
        l_n    pls_integer;
        l_id   number := p_help_id;
    begin
        assert_manage;
        select count(*) into l_n from xxfnd_applications where application_code = l_app;
        if l_n = 0 then
            raise_application_error(-20931, 'Choose a registered application.');
        end if;
        if l_kind not in ('GUIDE', 'MANUAL', 'VIDEO') then
            raise_application_error(-20932, 'The kind is Guide, Manual or Video.');
        end if;
        if trim(p_title) is null then
            raise_application_error(-20933, 'Enter a title.');
        end if;
        if l_kind = 'VIDEO' and trim(p_video_url) is null then
            raise_application_error(-20934, 'A video needs a link.');
        end if;
        if l_kind <> 'VIDEO' and trim(p_content) is null then
            raise_application_error(-20935, 'A guide or a manual needs text.');
        end if;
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
        return l_id;
    exception
        when dup_val_on_index then
            raise_application_error(-20937, 'This application, page, kind and title already have help material. Change the title or edit that one.');
    end save_material;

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
