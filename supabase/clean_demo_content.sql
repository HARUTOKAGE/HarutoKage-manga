-- Run in Supabase SQL Editor only if the earlier demo seed was applied.
-- Removes only the fictional sample titles shipped in the first starter ZIP.
-- Related chapter/page, favorite, reading-history, bookmark, comment and rating rows cascade.
delete from public.manga
where slug in ('ashes-of-the-sun','redline-ghosts','the-quiet-blade','moon-eater','paper-kingdom','cold-signal');
