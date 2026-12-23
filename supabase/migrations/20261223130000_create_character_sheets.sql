-- Structured, campaign-linked player character sheets.
create table if not exists public.character_sheets (
  character_id uuid primary key references public.characters(id) on delete cascade,
  campaign_id uuid not null references public.campaigns(id) on delete cascade,
  sheet_data jsonb not null default jsonb_build_object(
    'ability_scores', jsonb_build_object('str', 10, 'dex', 10, 'con', 10, 'int', 10, 'wis', 10, 'cha', 10),
    'armor_class', 10,
    'hit_points', jsonb_build_object('current', 1, 'maximum', 1, 'temporary', 0),
    'speed', 30,
    'proficiency_bonus', 2,
    'saving_throws', '[]'::jsonb,
    'skills', '[]'::jsonb,
    'features', '[]'::jsonb,
    'inventory', '[]'::jsonb,
    'spells', '[]'::jsonb,
    'currency', jsonb_build_object('cp', 0, 'sp', 0, 'ep', 0, 'gp', 0, 'pp', 0),
    'notes', ''
  ),
  updated_by uuid references auth.users(id) on delete set null,
  updated_at timestamptz not null default now(),
  constraint character_sheets_data_is_object check (jsonb_typeof(sheet_data) = 'object')
);
create index if not exists character_sheets_campaign_idx on public.character_sheets(campaign_id);
alter table public.character_sheets enable row level security;

-- Character owners must be able to see their own player character even when the
-- rest of the record is private to the campaign GM.
drop policy if exists characters_read_by_visibility on public.characters;
create policy characters_read_by_visibility on public.characters
for select to anon, authenticated
using (
  app_private.can_view_campaign_record(campaign_id, visibility)
  or owner_user_id = (select auth.uid())
);

create policy character_sheets_read_owner_or_visible on public.character_sheets
for select to authenticated
using (
  exists (
    select 1 from public.characters c
    where c.id = character_sheets.character_id
      and c.campaign_id = character_sheets.campaign_id
      and (
        c.owner_user_id = (select auth.uid())
        or app_private.current_campaign_role(c.campaign_id) = 'gm'
        or app_private.can_view_campaign_record(c.campaign_id, c.visibility)
      )
  )
);
create policy character_sheets_insert_owner_or_gm on public.character_sheets
for insert to authenticated
with check (
  updated_by = (select auth.uid())
  and exists (
    select 1 from public.characters c
    where c.id = character_sheets.character_id
      and c.campaign_id = character_sheets.campaign_id
      and (
        c.owner_user_id = (select auth.uid())
        or app_private.current_campaign_role(c.campaign_id) = 'gm'
      )
  )
);
create policy character_sheets_update_owner_or_gm on public.character_sheets
for update to authenticated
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
)
with check (
  updated_by = (select auth.uid())
  and exists (
    select 1 from public.characters c
    where c.id = character_sheets.character_id
      and c.campaign_id = character_sheets.campaign_id
      and (
        c.owner_user_id = (select auth.uid())
        or app_private.current_campaign_role(c.campaign_id) = 'gm'
      )
  )
);
create policy character_sheets_delete_gm on public.character_sheets
for delete to authenticated
using (app_private.current_campaign_role(campaign_id) = 'gm');

grant select, insert, update, delete on public.character_sheets to authenticated;
