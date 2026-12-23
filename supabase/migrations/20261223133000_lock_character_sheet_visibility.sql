-- Character sheets contain private player data. Campaign-visible character
-- records do not automatically make their full mechanical sheet visible.
drop policy if exists character_sheets_read_owner_or_visible on public.character_sheets;
create policy character_sheets_read_owner_or_gm on public.character_sheets
for select to authenticated
using (
  exists (
    select 1 from public.characters c
    where c.id = character_sheets.character_id
      and c.campaign_id = character_sheets.campaign_id
      and (
        c.owner_user_id = (select auth.uid())
        or app_private.current_campaign_role(c.campaign_id) = 'gm'
      )
  )
);
