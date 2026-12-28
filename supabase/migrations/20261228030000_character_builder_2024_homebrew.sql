-- 2024-first character builder and GM-reviewed homebrew.
-- Builder progress is stored under character_sheets.sheet_data.builder.
drop policy if exists characters_create_player_owned on public.characters;
create policy characters_create_player_owned on public.characters for insert to authenticated
with check (owner_user_id = (select auth.uid()) and created_by = (select auth.uid())
and kind = 'player_character' and visibility in ('draft'::public.content_visibility,'members'::public.content_visibility)
and app_private.current_campaign_role(campaign_id) = 'player');
drop policy if exists characters_edit_gm_or_owner on public.characters;
create policy characters_edit_gm_or_owner on public.characters for update to authenticated
using (app_private.current_campaign_role(campaign_id) = 'gm' or (owner_user_id = (select auth.uid()) and app_private.can_contribute_to_campaign(campaign_id)))
with check (app_private.current_campaign_role(campaign_id) = 'gm' or (
owner_user_id = (select auth.uid()) and created_by = (select auth.uid()) and kind = 'player_character'
and visibility in ('draft'::public.content_visibility,'members'::public.content_visibility)
and app_private.can_contribute_to_campaign(campaign_id)));
create table if not exists public.campaign_homebrew (
id uuid primary key default gen_random_uuid(), campaign_id uuid not null references public.campaigns(id) on delete cascade,
submitted_by uuid not null references auth.users(id), title text not null check(length(btrim(title)) between 2 and 120),
category text not null check(category in ('species','subclass','background','feat','spell','equipment','weapon','armor','feature','rule','other')),
ruleset text not null default '2024' check(ruleset in ('2024','2014-compatible','campaign-specific')),
summary text not null default '', content jsonb not null default '{}'::jsonb,
approval_status text not null default 'pending' check(approval_status in ('draft','pending','approved','rejected','archived')),
gm_reviewed_by uuid references auth.users(id), gm_reviewed_at timestamptz, gm_notes text not null default '',
version integer not null default 1 check(version > 0), created_at timestamptz not null default now(), updated_at timestamptz not null default now(),
constraint campaign_homebrew_review_consistency check ((approval_status in ('approved','rejected') and gm_reviewed_by is not null and gm_reviewed_at is not null) or approval_status not in ('approved','rejected')));
create index if not exists campaign_homebrew_campaign_status_idx on public.campaign_homebrew(campaign_id,approval_status,category);
alter table public.campaign_homebrew enable row level security;
revoke all on public.campaign_homebrew from anon;
grant select,insert,update,delete on public.campaign_homebrew to authenticated;
drop policy if exists campaign_homebrew_read on public.campaign_homebrew;
create policy campaign_homebrew_read on public.campaign_homebrew for select to authenticated using (
submitted_by = (select auth.uid()) or app_private.current_campaign_role(campaign_id) = 'gm'
or (approval_status = 'approved' and app_private.can_view_campaign_record(campaign_id,'members'::public.content_visibility)));
drop policy if exists campaign_homebrew_submit on public.campaign_homebrew;
create policy campaign_homebrew_submit on public.campaign_homebrew for insert to authenticated with check (
submitted_by = (select auth.uid()) and approval_status in ('draft','pending') and app_private.can_contribute_to_campaign(campaign_id));
drop policy if exists campaign_homebrew_update on public.campaign_homebrew;
create policy campaign_homebrew_update on public.campaign_homebrew for update to authenticated using (
app_private.current_campaign_role(campaign_id) = 'gm' or (submitted_by = (select auth.uid()) and approval_status in ('draft','pending')))
with check (app_private.current_campaign_role(campaign_id) = 'gm' or (submitted_by = (select auth.uid()) and approval_status in ('draft','pending') and app_private.can_contribute_to_campaign(campaign_id)));
drop policy if exists campaign_homebrew_delete_gm on public.campaign_homebrew;
create policy campaign_homebrew_delete_gm on public.campaign_homebrew for delete to authenticated using (app_private.current_campaign_role(campaign_id) = 'gm');
comment on table public.campaign_homebrew is 'Campaign-specific homebrew submissions; player proposals require explicit GM approval before use.';
comment on column public.character_sheets.sheet_data is 'Character sheet data; builder state is stored under sheet_data.builder with ruleset and schema_version.';
