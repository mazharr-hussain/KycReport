-- COMMON 155 (#452): a help video kept in the database. Run as XXFUSION. A video needs a link or a file; the file columns exist; an
-- unknown or disabled video is not served; the seeded GitHub links are switched off. Leaves nothing behind.
set serveroutput on size unlimited feedback off
declare
    l_n pls_integer;
    procedure ok(p_label varchar2, p_cond boolean) is
    begin
        dbms_output.put_line(case when p_cond then 'PASS ' else 'FAIL ' end || p_label);
    end;
begin
    begin
        insert into xxfnd_help_material (application_code, page_id, material_kind, title)
        values ('COMMON', 99155, 'VIDEO', 'No source');
        ok('a video without a link or a file is refused', false);
    exception
        when others then ok('a video without a link or a file is refused (' || sqlcode || ')', sqlcode = -2290);
    end;
    insert into xxfnd_help_material (application_code, page_id, material_kind, title, video_file, video_file_name, video_mime_type,
                                     video_file_size, enabled_flag)
    values ('COMMON', 99155, 'VIDEO', 'File only', to_blob(utl_raw.cast_to_raw('video')), 'a.mp4', 'video/mp4', 5, 'N');
    select count(*) into l_n from xxfnd_help_material where application_code = 'COMMON' and page_id = 99155 and video_file_size = 5;
    ok('a video with a file and no link is accepted', l_n = 1);
    begin
        xxfnd_help_pkg.download_video(-1);
        ok('an unknown video is not served', false);
    exception
        when others then ok('an unknown video is not served (' || sqlcode || ')', sqlcode = -20941);
    end;
    begin
        xxfnd_help_pkg.download_video(to_number(null));
        ok('no video id is not served', false);
    exception
        when others then ok('no video id is not served (' || sqlcode || ')', sqlcode = -20941);
    end;
    declare
        l_id number;
    begin
        select help_id into l_id from xxfnd_help_material where application_code = 'COMMON' and page_id = 99155;
        xxfnd_help_pkg.download_video(l_id);
        ok('a disabled video is not served', false);
    exception
        when others then ok('a disabled video is not served (' || sqlcode || ')', sqlcode = -20941);
    end;
    rollback;
    select count(*) into l_n from xxfnd_help_material where application_code = 'COMMON' and page_id = 99155;
    ok('nothing is left behind', l_n = 0);
    select count(*) into l_n from xxfnd_help_material
     where material_kind = 'VIDEO' and video_file_size is null and enabled_flag = 'Y'
       and video_url like 'https://github.com/%/releases/download/training-videos/common-%-training.mp4';
    ok('the seeded GitHub video links are switched off', l_n = 0);
end;
/
