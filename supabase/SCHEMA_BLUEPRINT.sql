-- Campaign Portal initial schema.
-- Applied to the Emerald Twilight Supabase project; campaign records are not included.

create type public.campaign_visibility as enum ('public', 'private');
create type public.member_role as enum ('gm', 'player', 'spectator');
create type public.member_status as enum ('invited', 'active', 'removed');
create type public.content_visibility as enum ('public', 'members', 'gm', 'draft');
create type public.campaign_page_type as enum ('article', 'location', 'npc', 'faction', 'item', 'clue', 'rule');
create type public.character_kind as enum ('player_character', 'npc');
create type public.session_status as enum ('planned', 'played', 'cancelled');

create table public.campaigns (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references auth.users(id) on delete restrict,
  slug text not null unique check (slug ~ '^[a-z0-9]+(?:-[a-z0-9]+)*$'),
  title text not null,
  game_system text not null default 'Dungeons & Dragons 5e',
  setting text,
  summary text not null default '',
  visibility public.campaign_visibility not null default 'private',
  theme jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.campaign_memberships (
  campaign_id uuid not null references public.campaigns(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  role public.member_role not null,
  status public.member_status not null default 'active',
  display_name text,
  joined_at timestamptz not null default now(),
  primary key (campaign_id, user_id)
);
create index campaign_memberships_user_idx on public.campaign_memberships(user_id, status);

create table public.world_pages (
  id uuid primary key default gen_random_uuid(),
  campaign_id uuid not null references public.campaigns(id) on delete cascade,
  parent_id uuid references public.world_pages(id) on delete set null,
  page_type public.campaign_page_type not null default 'article',
  slug text not null,
  title text not null,
  body_markdown text not null default '',
  summary text not null default '',
  visibility public.content_visibility not null default 'draft',
  canon_status text not null default 'Draft',
  source_url text,
  created_by uuid not null references auth.users(id) on delete restrict,
  updated_by uuid references auth.users(id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (campaign_id, slug)
);
create index world_pages_campaign_type_idx on public.world_pages(campaign_id, page_type);
create index world_pages_parent_idx on public.world_pages(parent_id);

create table public.sessions (
  id uuid primary key default gen_random_uuid(),
  campaign_id uuid not null references public.campaigns(id) on delete cascade,
  session_number integer,
  title text not null,
  scheduled_at timestamptz,
  status public.session_status not null default 'planned',
  visibility public.content_visibility not null default 'members',
  location_page_id uuid references public.world_pages(id) on delete set null,
  created_by uuid not null references auth.users(id) on delete restrict,
  created_at timestamptz not null default now(),
  unique (campaign_id, session_number)
);
create index sessions_campaign_date_idx on public.sessions(campaign_id, scheduled_at);

create table public.adventure_logs (
  id uuid primary key default gen_random_uuid(),
  campaign_id uuid not null references public.campaigns(id) on delete cascade,
  session_id uuid references public.sessions(id) on delete set null,
  title text not null,
  body_markdown text not null default '',
  visibility public.content_visibility not null default 'draft',
  published_at timestamptz,
  created_by uuid not null references auth.users(id) on delete restrict,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create index adventure_logs_campaign_date_idx on public.adventure_logs(campaign_id, created_at desc);

create table public.calendar_events (
  id uuid primary key default gen_random_uuid(),
  campaign_id uuid not null references public.campaigns(id) on delete cascade,
  title text not null,
  description text not null default '',
  starts_at timestamptz not null,
  ends_at timestamptz,
  event_kind text not null default 'game_session',
  visibility public.content_visibility not null default 'members',
  created_by uuid not null references auth.users(id) on delete restrict,
  created_at timestamptz not null default now(),
  check (ends_at is null or ends_at >= starts_at)
);
create index calendar_events_campaign_start_idx on public.calendar_events(campaign_id, starts_at);

create table public.event_responses (
  event_id uuid not null references public.calendar_events(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  response text not null check (response in ('yes', 'no', 'maybe')),
  updated_at timestamptz not null default now(),
  primary key (event_id, user_id)
);

create table public.characters (
  id uuid primary key default gen_random_uuid(),
  campaign_id uuid not null references public.campaigns(id) on delete cascade,
  owner_user_id uuid references auth.users(id) on delete set null,
  world_page_id uuid references public.world_pages(id) on delete set null,
  name text not null,
  kind public.character_kind not null,
  ancestry text,
  character_class text,
  level integer check (level is null or level > 0),
  short_bio text not null default '',
  sheet_url text,
  visibility public.content_visibility not null default 'members',
  created_by uuid not null references auth.users(id) on delete restrict,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create index characters_campaign_kind_idx on public.characters(campaign_id, kind);

create table public.character_sheets (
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
create index character_sheets_campaign_idx on public.character_sheets(campaign_id);

create table public.campaign_maps (
  id uuid primary key default gen_random_uuid(),
  campaign_id uuid not null references public.campaigns(id) on delete cascade,
  title text not null,
  image_path text,
  map_width integer not null default 1000 check (map_width > 0),
  map_height integer not null default 700 check (map_height > 0),
  visibility public.content_visibility not null default 'members',
  sort_order integer not null default 0,
  created_by uuid not null references auth.users(id) on delete restrict,
  created_at timestamptz not null default now()
);

create table public.map_markers (
  id uuid primary key default gen_random_uuid(),
  campaign_id uuid not null references public.campaigns(id) on delete cascade,
  map_id uuid not null references public.campaign_maps(id) on delete cascade,
  world_page_id uuid references public.world_pages(id) on delete set null,
  label text not null,
  marker_kind text not null default 'location',
  x numeric(7,6) not null check (x between 0 and 1),
  y numeric(7,6) not null check (y between 0 and 1),
  visibility public.content_visibility not null default 'members',
  notes text not null default '',
  created_by uuid not null references auth.users(id) on delete restrict,
  created_at timestamptz not null default now()
);
create index map_markers_map_idx on public.map_markers(map_id);

create table public.forum_threads (
  id uuid primary key default gen_random_uuid(),
  campaign_id uuid not null references public.campaigns(id) on delete cascade,
  title text not null,
  visibility public.content_visibility not null default 'members',
  locked boolean not null default false,
  pinned boolean not null default false,
  created_by uuid not null references auth.users(id) on delete restrict,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create index forum_threads_campaign_recent_idx on public.forum_threads(campaign_id, updated_at desc);

create table public.forum_posts (
  id uuid primary key default gen_random_uuid(),
  campaign_id uuid not null references public.campaigns(id) on delete cascade,
  thread_id uuid not null references public.forum_threads(id) on delete cascade,
  body_markdown text not null,
  created_by uuid not null references auth.users(id) on delete restrict,
  created_at timestamptz not null default now(),
  edited_at timestamptz
);
create index forum_posts_thread_idx on public.forum_posts(thread_id, created_at);

create table public.world_page_revisions (
  id uuid primary key default gen_random_uuid(),
  campaign_id uuid not null references public.campaigns(id) on delete cascade,
  page_id uuid not null references public.world_pages(id) on delete cascade,
  revision_number integer not null,
  title text not null,
  body_markdown text not null,
  visibility public.content_visibility not null,
  edited_by uuid not null references auth.users(id) on delete restrict,
  created_at timestamptz not null default now(),
  unique (page_id, revision_number)
);

-- Campaign asset metadata. Objects live in the private campaign-media bucket.
create table public.campaign_assets (
  id uuid primary key default gen_random_uuid(),
  campaign_id uuid not null references public.campaigns(id) on delete cascade,
  storage_path text not null unique,
  file_name text not null,
  media_type text not null,
  byte_size bigint not null check (byte_size >= 0),
  visibility public.content_visibility not null default 'members',
  created_by uuid not null references auth.users(id) on delete restrict,
  created_at timestamptz not null default now()
);

-- RLS helper functions live outside exposed schemas. They derive roles from the
-- campaign owner and membership rows, never from user-editable JWT metadata.
create schema if not exists app_private;
revoke all on schema app_private from public;
grant usage on schema app_private to anon, authenticated;

create function app_private.current_campaign_role(target_campaign_id uuid)
returns text
language sql
stable
security definer
set search_path = ''
as $$
  select case
    when c.owner_id = (select auth.uid()) then 'gm'
    else m.role::text
  end
  from public.campaigns c
  left join public.campaign_memberships m
    on m.campaign_id = c.id
   and m.user_id = (select auth.uid())
   and m.status = 'active'
  where c.id = target_campaign_id
$$;

create function app_private.can_view_campaign_record(
  target_campaign_id uuid,
  target_visibility public.content_visibility
)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1
    from public.campaigns c
    where c.id = target_campaign_id
      and (
        (c.visibility = 'public' and target_visibility = 'public')
        or app_private.current_campaign_role(c.id) = 'gm'
        or (target_visibility = 'members' and app_private.current_campaign_role(c.id) in ('player', 'spectator'))
      )
  )
$$;

create function app_private.can_contribute_to_campaign(target_campaign_id uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select app_private.current_campaign_role(target_campaign_id) in ('gm', 'player')
$$;

revoke all on function app_private.current_campaign_role(uuid) from public;
revoke all on function app_private.can_view_campaign_record(uuid, public.content_visibility) from public;
revoke all on function app_private.can_contribute_to_campaign(uuid) from public;
grant execute on function app_private.current_campaign_role(uuid) to anon, authenticated;
grant execute on function app_private.can_view_campaign_record(uuid, public.content_visibility) to anon, authenticated;
grant execute on function app_private.can_contribute_to_campaign(uuid) to anon, authenticated;

-- Every public-schema table has RLS enabled. Add policies before exposing data.
alter table public.campaigns enable row level security;
alter table public.campaign_memberships enable row level security;
alter table public.world_pages enable row level security;
alter table public.sessions enable row level security;
alter table public.adventure_logs enable row level security;
alter table public.calendar_events enable row level security;
alter table public.event_responses enable row level security;
alter table public.characters enable row level security;
alter table public.character_sheets enable row level security;
alter table public.campaign_maps enable row level security;
alter table public.map_markers enable row level security;
alter table public.forum_threads enable row level security;
alter table public.forum_posts enable row level security;
alter table public.world_page_revisions enable row level security;
alter table public.campaign_assets enable row level security;

create policy campaigns_read_public_or_member on public.campaigns
for select to anon, authenticated
using (visibility = 'public' or owner_id = (select auth.uid()) or app_private.current_campaign_role(id) is not null);
create policy campaigns_create_owner on public.campaigns
for insert to authenticated with check (owner_id = (select auth.uid()));
create policy campaigns_update_gm on public.campaigns
for update to authenticated
using (app_private.current_campaign_role(id) = 'gm')
with check (app_private.current_campaign_role(id) = 'gm');

create policy memberships_read_self_or_gm on public.campaign_memberships
for select to authenticated
using (user_id = (select auth.uid()) or app_private.current_campaign_role(campaign_id) = 'gm');
create policy memberships_manage_gm on public.campaign_memberships
for all to authenticated
using (app_private.current_campaign_role(campaign_id) = 'gm')
with check (app_private.current_campaign_role(campaign_id) = 'gm');

create policy world_pages_read_by_visibility on public.world_pages
for select to anon, authenticated
using (
  app_private.can_view_campaign_record(campaign_id, visibility)
  or (visibility = 'draft' and created_by = (select auth.uid()) and app_private.can_contribute_to_campaign(campaign_id))
);
create policy world_pages_create_member on public.world_pages
for insert to authenticated
with check (
  created_by = (select auth.uid())
  and app_private.can_contribute_to_campaign(campaign_id)
  and (visibility <> 'gm' or app_private.current_campaign_role(campaign_id) = 'gm')
);
create policy world_pages_edit_gm_or_author on public.world_pages
for update to authenticated
using (app_private.current_campaign_role(campaign_id) = 'gm' or (created_by = (select auth.uid()) and app_private.can_contribute_to_campaign(campaign_id) and visibility <> 'gm'))
with check (app_private.current_campaign_role(campaign_id) = 'gm' or (created_by = (select auth.uid()) and app_private.can_contribute_to_campaign(campaign_id) and visibility <> 'gm'));
create policy world_pages_delete_gm on public.world_pages
for delete to authenticated using (app_private.current_campaign_role(campaign_id) = 'gm');

create policy sessions_read_by_visibility on public.sessions
for select to anon, authenticated using (app_private.can_view_campaign_record(campaign_id, visibility));
create policy sessions_manage_gm on public.sessions
for all to authenticated
using (app_private.current_campaign_role(campaign_id) = 'gm')
with check (app_private.current_campaign_role(campaign_id) = 'gm' and created_by = (select auth.uid()));

create policy adventure_logs_read_by_visibility on public.adventure_logs
for select to anon, authenticated
using (app_private.can_view_campaign_record(campaign_id, visibility) or (created_by = (select auth.uid()) and visibility = 'draft' and app_private.can_contribute_to_campaign(campaign_id)));
create policy adventure_logs_contribute on public.adventure_logs
for insert to authenticated
with check (created_by = (select auth.uid()) and app_private.can_contribute_to_campaign(campaign_id) and (visibility <> 'gm' or app_private.current_campaign_role(campaign_id) = 'gm'));
create policy adventure_logs_edit_gm_or_author on public.adventure_logs
for update to authenticated
using (app_private.current_campaign_role(campaign_id) = 'gm' or (created_by = (select auth.uid()) and app_private.can_contribute_to_campaign(campaign_id) and visibility <> 'gm'))
with check (app_private.current_campaign_role(campaign_id) = 'gm' or (created_by = (select auth.uid()) and app_private.can_contribute_to_campaign(campaign_id) and visibility <> 'gm'));

create policy calendar_read_by_visibility on public.calendar_events
for select to anon, authenticated using (app_private.can_view_campaign_record(campaign_id, visibility));
create policy calendar_manage_gm on public.calendar_events
for all to authenticated
using (app_private.current_campaign_role(campaign_id) = 'gm')
with check (app_private.current_campaign_role(campaign_id) = 'gm' and created_by = (select auth.uid()));
create policy event_responses_read_member on public.event_responses
for select to authenticated using (user_id = (select auth.uid()) or exists (select 1 from public.calendar_events e where e.id = event_id and app_private.can_view_campaign_record(e.campaign_id, e.visibility)));
create policy event_responses_manage_self on public.event_responses
for all to authenticated
using (
  user_id = (select auth.uid())
  and exists (select 1 from public.calendar_events e where e.id = event_id and app_private.can_contribute_to_campaign(e.campaign_id))
)
with check (
  user_id = (select auth.uid())
  and exists (select 1 from public.calendar_events e where e.id = event_id and app_private.can_contribute_to_campaign(e.campaign_id))
);

create policy characters_read_by_visibility on public.characters
for select to anon, authenticated
using (app_private.can_view_campaign_record(campaign_id, visibility) or owner_user_id = (select auth.uid()));
create policy characters_create_gm on public.characters
for insert to authenticated with check (app_private.current_campaign_role(campaign_id) = 'gm' and created_by = (select auth.uid()));
create policy characters_edit_gm_or_owner on public.characters
for update to authenticated
using (app_private.current_campaign_role(campaign_id) = 'gm' or (owner_user_id = (select auth.uid()) and app_private.can_contribute_to_campaign(campaign_id)))
with check (app_private.current_campaign_role(campaign_id) = 'gm' or (owner_user_id = (select auth.uid()) and app_private.can_contribute_to_campaign(campaign_id)));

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
      and (c.owner_user_id = (select auth.uid()) or app_private.current_campaign_role(c.campaign_id) = 'gm')
  )
);
create policy character_sheets_update_owner_or_gm on public.character_sheets
for update to authenticated
using (
  exists (
    select 1 from public.characters c
    where c.id = character_sheets.character_id
      and c.campaign_id = character_sheets.campaign_id
      and (c.owner_user_id = (select auth.uid()) or app_private.current_campaign_role(c.campaign_id) = 'gm')
  )
)
with check (
  updated_by = (select auth.uid())
  and exists (
    select 1 from public.characters c
    where c.id = character_sheets.character_id
      and c.campaign_id = character_sheets.campaign_id
      and (c.owner_user_id = (select auth.uid()) or app_private.current_campaign_role(c.campaign_id) = 'gm')
  )
);
create policy character_sheets_delete_gm on public.character_sheets
for delete to authenticated using (app_private.current_campaign_role(campaign_id) = 'gm');

create policy maps_read_by_visibility on public.campaign_maps
for select to anon, authenticated using (app_private.can_view_campaign_record(campaign_id, visibility));
create policy maps_manage_gm on public.campaign_maps
for all to authenticated
using (app_private.current_campaign_role(campaign_id) = 'gm')
with check (app_private.current_campaign_role(campaign_id) = 'gm' and created_by = (select auth.uid()));
create policy markers_read_by_visibility on public.map_markers
for select to anon, authenticated using (app_private.can_view_campaign_record(campaign_id, visibility));
create policy markers_manage_gm on public.map_markers
for all to authenticated
using (app_private.current_campaign_role(campaign_id) = 'gm')
with check (app_private.current_campaign_role(campaign_id) = 'gm' and created_by = (select auth.uid()));

create policy forum_threads_read_by_visibility on public.forum_threads
for select to anon, authenticated using (app_private.can_view_campaign_record(campaign_id, visibility));
create policy forum_threads_create_member on public.forum_threads
for insert to authenticated with check (created_by = (select auth.uid()) and app_private.can_contribute_to_campaign(campaign_id) and visibility <> 'gm');
create policy forum_threads_edit_author_or_gm on public.forum_threads
for update to authenticated
using (app_private.current_campaign_role(campaign_id) = 'gm' or (created_by = (select auth.uid()) and app_private.can_contribute_to_campaign(campaign_id)))
with check (app_private.current_campaign_role(campaign_id) = 'gm' or (created_by = (select auth.uid()) and app_private.can_contribute_to_campaign(campaign_id) and visibility <> 'gm'));
create policy forum_posts_read_thread_visibility on public.forum_posts
for select to anon, authenticated using (
  exists (select 1 from public.forum_threads t where t.id = thread_id and app_private.can_view_campaign_record(t.campaign_id, t.visibility))
);
create policy forum_posts_create_member on public.forum_posts
for insert to authenticated with check (
  created_by = (select auth.uid())
  and app_private.can_contribute_to_campaign(campaign_id)
  and exists (
    select 1 from public.forum_threads t
    where t.id = forum_posts.thread_id and t.campaign_id = forum_posts.campaign_id
      and not t.locked and t.visibility <> 'gm'
      and app_private.can_view_campaign_record(t.campaign_id, t.visibility)
  )
);
create policy forum_posts_edit_author_or_gm on public.forum_posts
for update to authenticated
using (app_private.current_campaign_role(campaign_id) = 'gm' or (created_by = (select auth.uid()) and app_private.can_contribute_to_campaign(campaign_id)))
with check (
  app_private.current_campaign_role(campaign_id) = 'gm'
  or (created_by = (select auth.uid()) and app_private.can_contribute_to_campaign(campaign_id)
    and exists (
      select 1 from public.forum_threads t
      where t.id = forum_posts.thread_id and t.campaign_id = forum_posts.campaign_id
        and not t.locked and t.visibility <> 'gm'
        and app_private.can_view_campaign_record(t.campaign_id, t.visibility)
    ))
);

create policy revisions_read_gm on public.world_page_revisions
for select to authenticated using (app_private.current_campaign_role(campaign_id) = 'gm');
create policy revisions_create_gm on public.world_page_revisions
for insert to authenticated with check (app_private.current_campaign_role(campaign_id) = 'gm' and edited_by = (select auth.uid()));
create policy assets_read_by_visibility on public.campaign_assets
for select to anon, authenticated using (app_private.can_view_campaign_record(campaign_id, visibility));
create policy assets_manage_gm on public.campaign_assets
for all to authenticated
using (app_private.current_campaign_role(campaign_id) = 'gm')
with check (app_private.current_campaign_role(campaign_id) = 'gm' and created_by = (select auth.uid()));

-- Storage bucket and policies are configured after the campaign-media bucket is
-- created in Supabase Storage. Object names use {campaign UUID}/{visibility}/file.
insert into storage.buckets (id, name, public)
values ('campaign-media', 'campaign-media', false)
on conflict (id) do nothing;

create policy campaign_media_read on storage.objects
for select to anon, authenticated
using (
  bucket_id = 'campaign-media'
  and (storage.foldername(name))[1] ~* '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$'
  and (storage.foldername(name))[2] in ('public','members','gm','draft')
  and app_private.can_view_campaign_record((storage.foldername(name))[1]::uuid, (storage.foldername(name))[2]::public.content_visibility)
);
create policy campaign_media_insert_gm on storage.objects
for insert to authenticated
with check (
  bucket_id = 'campaign-media'
  and (storage.foldername(name))[1] ~* '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$'
  and app_private.current_campaign_role((storage.foldername(name))[1]::uuid) = 'gm'
);

-- Grant API access; row policies above remain the authorization boundary.
grant select on public.campaigns, public.world_pages, public.sessions,
  public.adventure_logs, public.calendar_events, public.characters,
  public.campaign_maps, public.map_markers, public.forum_threads,
  public.forum_posts, public.campaign_assets to anon, authenticated;
grant select, insert, update, delete on public.character_sheets to authenticated;
grant insert, update, delete on public.campaigns, public.campaign_memberships,
  public.world_pages, public.sessions, public.adventure_logs,
  public.calendar_events, public.event_responses, public.characters,
  public.campaign_maps, public.map_markers, public.forum_threads,
  public.forum_posts, public.world_page_revisions, public.campaign_assets to authenticated;
grant select on public.campaign_memberships, public.event_responses,
  public.world_page_revisions to authenticated;

