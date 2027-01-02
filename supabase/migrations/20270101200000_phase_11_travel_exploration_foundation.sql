-- Phase 11.1: campaign travel, discovery, and regional-state foundation.
-- In-world chronology uses the Calendar of Harptos fields, never real-world timestamps.
create table public.campaign_travel_journeys (
  id uuid primary key default gen_random_uuid(),
  campaign_id uuid not null references public.campaigns(id) on delete cascade,
  title text not null check (length(btrim(title)) between 1 and 160),
  summary text not null default '',
  origin_page_id uuid references public.world_pages(id) on delete set null,
  destination_page_id uuid references public.world_pages(id) on delete set null,
  travel_mode text not null default 'overland'
    check (travel_mode in ('overland','mounted','water','sea','air','magical','other')),
  status text not null default 'planned'
    check (status in ('planned','in_progress','completed','abandoned')),
  estimated_days numeric(8,2) check (estimated_days is null or estimated_days > 0),
  actual_days numeric(8,2) check (actual_days is null or actual_days > 0),
  world_start_year integer,
  world_start_month text,
  world_start_day integer,
  world_start_festival text,
  world_end_year integer,
  world_end_month text,
  world_end_day integer,
  world_end_festival text,
  visibility public.content_visibility not null default 'gm',
  created_by uuid not null references auth.users(id) on delete restrict,
  updated_by uuid references auth.users(id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint travel_journeys_start_date_valid check (
    (world_start_year is null and world_start_month is null and world_start_day is null and world_start_festival is null)
    or (world_start_year between 1 and 9999 and (
      (world_start_month in ('Hammer','Alturiak','Ches','Tarsakh','Mirtul','Kythorn','Flamerule','Eleasis','Eleint','Marpenoth','Uktar','Nightal') and world_start_day between 1 and 30 and world_start_festival is null)
      or (world_start_month is null and world_start_day is null and world_start_festival in ('Midwinter','Greengrass','Midsummer','Shieldmeet','Highharvestide','Feast of the Moon'))
    ))
  ),
  constraint travel_journeys_end_date_valid check (
    (world_end_year is null and world_end_month is null and world_end_day is null and world_end_festival is null)
    or (world_end_year between 1 and 9999 and (
      (world_end_month in ('Hammer','Alturiak','Ches','Tarsakh','Mirtul','Kythorn','Flamerule','Eleasis','Eleint','Marpenoth','Uktar','Nightal') and world_end_day between 1 and 30 and world_end_festival is null)
      or (world_end_month is null and world_end_day is null and world_end_festival in ('Midwinter','Greengrass','Midsummer','Shieldmeet','Highharvestide','Feast of the Moon'))
    ))
  )
);
create index campaign_travel_journeys_campaign_status_idx
  on public.campaign_travel_journeys(campaign_id,status);

create table public.campaign_travel_stops (
  id uuid primary key default gen_random_uuid(),
  campaign_id uuid not null references public.campaigns(id) on delete cascade,
  journey_id uuid not null references public.campaign_travel_journeys(id) on delete cascade,
  stop_order integer not null check (stop_order > 0),
  world_page_id uuid references public.world_pages(id) on delete set null,
  stop_name text not null check (length(btrim(stop_name)) between 1 and 160),
  notes text not null default '',
  estimated_days_from_previous numeric(8,2) check (estimated_days_from_previous is null or estimated_days_from_previous >= 0),
  unique (journey_id,stop_order),
  unique (id,campaign_id)
);
create index campaign_travel_stops_journey_idx
  on public.campaign_travel_stops(journey_id,stop_order);

create table public.campaign_discoveries (
  id uuid primary key default gen_random_uuid(),
  campaign_id uuid not null references public.campaigns(id) on delete cascade,
  journey_id uuid references public.campaign_travel_journeys(id) on delete set null,
  world_page_id uuid references public.world_pages(id) on delete set null,
  title text not null check (length(btrim(title)) between 1 and 160),
  description text not null default '',
  discovery_type text not null default 'location'
    check (discovery_type in ('location','landmark','resource','secret','faction','hazard','lore','other')),
  world_year integer,
  world_month text,
  world_day integer,
  world_festival text,
  visibility public.content_visibility not null default 'gm',
  discovered_by uuid references auth.users(id) on delete set null,
  revealed_at timestamptz,
  created_by uuid not null references auth.users(id) on delete restrict,
  created_at timestamptz not null default now(),
  constraint campaign_discoveries_world_date_valid check (
    (world_year is null and world_month is null and world_day is null and world_festival is null)
    or (world_year between 1 and 9999 and (
      (world_month in ('Hammer','Alturiak','Ches','Tarsakh','Mirtul','Kythorn','Flamerule','Eleasis','Eleint','Marpenoth','Uktar','Nightal') and world_day between 1 and 30 and world_festival is null)
      or (world_month is null and world_day is null and world_festival in ('Midwinter','Greengrass','Midsummer','Shieldmeet','Highharvestide','Feast of the Moon'))
    ))
  )
);
create index campaign_discoveries_campaign_date_idx
  on public.campaign_discoveries(campaign_id,world_year,world_month,world_day);

create table public.campaign_regional_states (
  id uuid primary key default gen_random_uuid(),
  campaign_id uuid not null references public.campaigns(id) on delete cascade,
  world_page_id uuid references public.world_pages(id) on delete set null,
  state_key text not null check (length(btrim(state_key)) between 1 and 100),
  title text not null check (length(btrim(title)) between 1 and 160),
  description text not null default '',
  state_category text not null default 'general'
    check (state_category in ('political','faction','environmental','danger','resource','general')),
  severity integer not null default 1 check (severity between 1 and 5),
  active boolean not null default true,
  world_year integer,
  world_month text,
  world_day integer,
  world_festival text,
  visibility public.content_visibility not null default 'gm',
  created_by uuid not null references auth.users(id) on delete restrict,
  updated_by uuid references auth.users(id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint campaign_regional_states_world_date_valid check (
    (world_year is null and world_month is null and world_day is null and world_festival is null)
    or (world_year between 1 and 9999 and (
      (world_month in ('Hammer','Alturiak','Ches','Tarsakh','Mirtul','Kythorn','Flamerule','Eleasis','Eleint','Marpenoth','Uktar','Nightal') and world_day between 1 and 30 and world_festival is null)
      or (world_month is null and world_day is null and world_festival in ('Midwinter','Greengrass','Midsummer','Shieldmeet','Highharvestide','Feast of the Moon'))
    ))
  )
);
create index campaign_regional_states_campaign_active_idx
  on public.campaign_regional_states(campaign_id,active,world_page_id);

-- Ensure child records cannot cross campaign boundaries.
alter table public.campaign_travel_journeys
  add constraint campaign_travel_journeys_id_campaign_uidx unique(id,campaign_id);
alter table public.campaign_travel_stops
  add constraint campaign_travel_stops_journey_campaign_fk
  foreign key (journey_id,campaign_id)
  references public.campaign_travel_journeys(id,campaign_id) on delete cascade;
alter table public.campaign_discoveries
  add constraint campaign_discoveries_journey_campaign_fk
  foreign key (journey_id,campaign_id)
  references public.campaign_travel_journeys(id,campaign_id) on delete set null (journey_id);

alter table public.campaign_travel_journeys enable row level security;
alter table public.campaign_travel_stops enable row level security;
alter table public.campaign_discoveries enable row level security;
alter table public.campaign_regional_states enable row level security;

create policy travel_journeys_read_visibility on public.campaign_travel_journeys
  for select to anon,authenticated
  using (app_private.can_view_campaign_record(campaign_id,visibility));
create policy travel_journeys_insert_gm on public.campaign_travel_journeys
  for insert to authenticated
  with check (app_private.current_campaign_role(campaign_id)='gm' and created_by=(select auth.uid()));
create policy travel_journeys_update_gm on public.campaign_travel_journeys
  for update to authenticated
  using (app_private.current_campaign_role(campaign_id)='gm')
  with check (app_private.current_campaign_role(campaign_id)='gm');
create policy travel_journeys_delete_gm on public.campaign_travel_journeys
  for delete to authenticated
  using (app_private.current_campaign_role(campaign_id)='gm');

create policy travel_stops_read_visibility on public.campaign_travel_stops
  for select to anon,authenticated
  using (exists(select 1 from public.campaign_travel_journeys j where j.id=journey_id and j.campaign_id=campaign_id and app_private.can_view_campaign_record(j.campaign_id,j.visibility)));
create policy travel_stops_insert_gm on public.campaign_travel_stops
  for insert to authenticated
  with check (app_private.current_campaign_role(campaign_id)='gm' and exists(select 1 from public.campaign_travel_journeys j where j.id=journey_id and j.campaign_id=campaign_id));
create policy travel_stops_update_gm on public.campaign_travel_stops
  for update to authenticated
  using (app_private.current_campaign_role(campaign_id)='gm')
  with check (app_private.current_campaign_role(campaign_id)='gm' and exists(select 1 from public.campaign_travel_journeys j where j.id=journey_id and j.campaign_id=campaign_id));
create policy travel_stops_delete_gm on public.campaign_travel_stops
  for delete to authenticated
  using (app_private.current_campaign_role(campaign_id)='gm');

create policy discoveries_read_visibility on public.campaign_discoveries
  for select to anon,authenticated
  using (app_private.can_view_campaign_record(campaign_id,visibility));
create policy discoveries_insert_gm on public.campaign_discoveries
  for insert to authenticated
  with check (app_private.current_campaign_role(campaign_id)='gm' and created_by=(select auth.uid()));
create policy discoveries_update_gm on public.campaign_discoveries
  for update to authenticated
  using (app_private.current_campaign_role(campaign_id)='gm')
  with check (app_private.current_campaign_role(campaign_id)='gm');
create policy discoveries_delete_gm on public.campaign_discoveries
  for delete to authenticated
  using (app_private.current_campaign_role(campaign_id)='gm');

create policy regional_states_read_visibility on public.campaign_regional_states
  for select to anon,authenticated
  using (app_private.can_view_campaign_record(campaign_id,visibility));
create policy regional_states_insert_gm on public.campaign_regional_states
  for insert to authenticated
  with check (app_private.current_campaign_role(campaign_id)='gm' and created_by=(select auth.uid()));
create policy regional_states_update_gm on public.campaign_regional_states
  for update to authenticated
  using (app_private.current_campaign_role(campaign_id)='gm')
  with check (app_private.current_campaign_role(campaign_id)='gm');
create policy regional_states_delete_gm on public.campaign_regional_states
  for delete to authenticated
  using (app_private.current_campaign_role(campaign_id)='gm');

grant select on public.campaign_travel_journeys,public.campaign_travel_stops,public.campaign_discoveries,public.campaign_regional_states to anon,authenticated;
grant insert,update,delete on public.campaign_travel_journeys,public.campaign_travel_stops,public.campaign_discoveries,public.campaign_regional_states to authenticated;
