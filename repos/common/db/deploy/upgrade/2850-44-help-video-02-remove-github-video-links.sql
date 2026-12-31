--------------------------------------------------------------------------------
-- 44 COMMON 155 (#452): the videos are kept in the database now. The video links COMMON 153 seeded (the GitHub release
-- training-videos, never filled) are removed; a link an administrator added or changed, and every uploaded file, is kept.
-- Idempotent.
--------------------------------------------------------------------------------
begin
    delete from xxfnd_help_material
     where material_kind = 'VIDEO'
       and video_file_size is null
       and video_url like 'https://github.com/%/releases/download/training-videos/common-%-training.mp4';
    commit;
end;
/
