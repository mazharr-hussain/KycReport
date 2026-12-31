--------------------------------------------------------------------------------
-- 44 COMMON 155 (#452): the videos are kept in the database now. The video links COMMON 153 seeded (the GitHub release
-- training-videos, never filled) are switched off (not deleted: an upgrade never loses a row); a link an administrator added or changed,
-- and every uploaded file, is untouched. An administrator can delete the switched-off rows on the Help Material screen. Idempotent.
--------------------------------------------------------------------------------
begin
    update xxfnd_help_material
       set enabled_flag = 'N'
     where material_kind = 'VIDEO'
       and video_file_size is null
       and enabled_flag = 'Y'
       and video_url like 'https://github.com/%/releases/download/training-videos/common-%-training.mp4';
    commit;
end;
/
