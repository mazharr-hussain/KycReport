--------------------------------------------------------------------------------
-- 44 COMMON 155 (#452): a help video can be the uploaded file itself (kept in the database and played from there), as well as a
-- link. COMMON only (XXFUSION), after script 43. Every step is checked: a re-run changes nothing.
--   VIDEO_FILE (the file), VIDEO_FILE_NAME, VIDEO_MIME_TYPE, VIDEO_FILE_SIZE; a VIDEO needs a link or a file.
--------------------------------------------------------------------------------
begin
    xxfnd_ddl_pkg.add_column('XXFND_HELP_MATERIAL', 'VIDEO_FILE', 'blob');
    xxfnd_ddl_pkg.add_column('XXFND_HELP_MATERIAL', 'VIDEO_FILE_NAME', 'varchar2(400)');
    xxfnd_ddl_pkg.add_column('XXFND_HELP_MATERIAL', 'VIDEO_MIME_TYPE', 'varchar2(255)');
    xxfnd_ddl_pkg.add_column('XXFND_HELP_MATERIAL', 'VIDEO_FILE_SIZE', 'number');
    -- a video needs a link or a file (was: a link)
    xxfnd_ddl_pkg.drop_constraint('XXFND_HELP_MATERIAL', 'XXFND_HELP_MATERIAL_CK4');
    xxfnd_ddl_pkg.add_constraint('XXFND_HELP_MATERIAL', 'XXFND_HELP_MATERIAL_CK4',
        q'~check ((material_kind = 'VIDEO' and (video_url is not null or video_file_size is not null)) or (material_kind <> 'VIDEO' and content is not null))~');
end;
/
