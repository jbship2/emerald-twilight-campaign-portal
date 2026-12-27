-- Campaign-scoped creature library, quest links, encounters, and safe player combat roster.
-- After applying, add creature_compendium to the Supabase Data API exposed schemas.
create schema if not exists creature_compendium;
revoke all on schema creature_compendium from public, anon;
grant usage on schema creature_compendium to authenticated;

create table creature_compendium.creature_profiles (
  id uuid primary key default gen_random_uuid(),
  campaign_id uuid not null references public.campaigns(id) on delete cascade,
  profile_kind text not null default 'base' check (profile_kind in ('base','variant')),
  base_profile_id uuid,
  name text not null check (length(trim(name)) between 1 and 160),
  size text not null default '',
  creature_type text not null default '',
  alignment text not null default '',
  challenge_rating text not null default '',
  experience_points integer check (experience_points is null or experience_points >= 0),
  armor_class integer check (armor_class is null or armor_class between 0 and 100),
  hit_points integer check (hit_points is null or hit_points >= 0),
  hit_dice text not null default '',
  speed jsonb not null default '{}'::jsonb check (jsonb_typeof(speed)='object'),
  ability_scores jsonb not null default '{}'::jsonb check (jsonb_typeof(ability_scores)='object'),
  saving_throws jsonb not null default '[]'::jsonb check (jsonb_typeof(saving_throws)='array'),
  skills jsonb not null default '[]'::jsonb check (jsonb_typeof(skills)='array'),
  defenses jsonb not null default '{}'::jsonb check (jsonb_typeof(defenses)='object'),
  senses text not null default '',
  languages text not null default '',
  traits jsonb not null default '[]'::jsonb check (jsonb_typeof(traits)='array'),
  actions jsonb not null default '[]'::jsonb check (jsonb_typeof(actions)='array'),
  reactions jsonb not null default '[]'::jsonb check (jsonb_typeof(reactions)='array'),
  legendary_actions jsonb not null default '[]'::jsonb check (jsonb_typeof(legendary_actions)='array'),
  modifications jsonb not null default '[]'::jsonb check (jsonb_typeof(modifications)='array'),
  source_name text not null default '',
  source_reference text not null default '',
  edition text not null default '',
  notes text not null default '',
  visibility public.content_visibility not null default 'gm',
  review_status text not null default 'approved' check (review_status in ('approved','needs_review','unverified')),
  archived boolean not null default false,
  created_by uuid not null references auth.users(id) on delete restrict,
  updated_by uuid references auth.users(id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (id,campaign_id),
  constraint creature_profile_kind_base_ref check (
    (profile_kind='base' and base_profile_id is null) or
    (profile_kind='variant' and base_profile_id is not null)
  ),
  constraint creature_profile_base_same_campaign
    foreign key (base_profile_id,campaign_id)
    references creature_compendium.creature_profiles(id,campaign_id) on delete cascade
);
create index creature_profiles_campaign_name_idx on creature_compendium.creature_profiles(campaign_id,lower(name)) where archived=false;
create index creature_profiles_campaign_cr_idx on creature_compendium.creature_profiles(campaign_id,challenge_rating) where archived=false;
create index creature_profiles_base_idx on creature_compendium.creature_profiles(campaign_id,base_profile_id) where base_profile_id is not null;

create table creature_compendium.creature_profile_modifications (
  id uuid primary key default gen_random_uuid(),
  campaign_id uuid not null references public.campaigns(id) on delete cascade,
  profile_id uuid not null,
  label text not null check (length(trim(label)) between 1 and 120),
  notes text not null default '',
  changes jsonb not null default '{}'::jsonb check (jsonb_typeof(changes)='object'),
  sort_order integer not null default 0,
  created_by uuid not null references auth.users(id) on delete restrict,
  created_at timestamptz not null default now(),
  foreign key (profile_id,campaign_id)
    references creature_compendium.creature_profiles(id,campaign_id) on delete cascade
);
create index creature_profile_modifications_profile_idx on creature_compendium.creature_profile_modifications(campaign_id,profile_id,sort_order);

create table creature_compendium.creature_quest_links (
  id uuid primary key default gen_random_uuid(),
  campaign_id uuid not null references public.campaigns(id) on delete cascade,
  creature_id uuid not null,
  world_page_id uuid not null references public.world_pages(id) on delete cascade,
  relationship text not null default 'appears_in'
    check (relationship in ('appears_in','boss','ally','summon','guardian','other')),
  notes text not null default '',
  created_by uuid not null references auth.users(id) on delete restrict,
  created_at timestamptz not null default now(),
  unique (creature_id,world_page_id,relationship),
  foreign key (creature_id,campaign_id)
    references creature_compendium.creature_profiles(id,campaign_id) on delete cascade
);
create index creature_quest_links_page_idx on creature_compendium.creature_quest_links(campaign_id,world_page_id);

create table creature_compendium.encounters (
  id uuid primary key default gen_random_uuid(),
  campaign_id uuid not null references public.campaigns(id) on delete cascade,
  title text not null check (length(trim(title)) between 1 and 160),
  world_page_id uuid references public.world_pages(id) on delete set null,
  session_id uuid references public.sessions(id) on delete set null,
  location text not null default '',
  status text not null default 'planned' check (status in ('planned','active','complete','cancelled')),
  visibility public.content_visibility not null default 'gm',
  current_round integer not null default 0 check (current_round >= 0),
  active_sort_order integer,
  created_by uuid not null references auth.users(id) on delete restrict,
  updated_at timestamptz not null default now(),
  created_at timestamptz not null default now(),
  unique (id,campaign_id)
);
create index creature_encounters_campaign_status_idx on creature_compendium.encounters(campaign_id,status,created_at desc);

-- Player-visible columns only. Secret stat blocks and exact HP stay in encounter_creature_gm_state.
create table creature_compendium.encounter_creatures (
  id uuid primary key default gen_random_uuid(),
  campaign_id uuid not null references public.campaigns(id) on delete cascade,
  encounter_id uuid not null,
  profile_id uuid,
  display_name text not null check (length(trim(display_name)) between 1 and 160),
  quantity integer not null default 1 check (quantity between 1 and 1000),
  initiative numeric(6,2),
  sort_order integer not null default 0,
  visible_to_players boolean not null default false,
  public_hp_status text not null default 'unknown'
    check (public_hp_status in ('unknown','unharmed','wounded','bloodied','critical','defeated')),
  public_conditions text not null default '',
  unique (id,campaign_id),
  foreign key (encounter_id,campaign_id)
    references creature_compendium.encounters(id,campaign_id) on delete cascade,
  foreign key (profile_id,campaign_id)
    references creature_compendium.creature_profiles(id,campaign_id) on delete set null (profile_id)
);
create index encounter_creatures_order_idx on creature_compendium.encounter_creatures(campaign_id,encounter_id,sort_order,initiative);

create table creature_compendium.encounter_creature_gm_state (
  encounter_creature_id uuid primary key,
  campaign_id uuid not null references public.campaigns(id) on delete cascade,
  current_hp integer,
  maximum_hp integer,
  armor_class integer,
  conditions jsonb not null default '[]'::jsonb check (jsonb_typeof(conditions)='array'),
  stat_snapshot jsonb not null default '{}'::jsonb check (jsonb_typeof(stat_snapshot)='object'),
  modifications jsonb not null default '[]'::jsonb check (jsonb_typeof(modifications)='array'),
  gm_notes text not null default '',
  updated_at timestamptz not null default now(),
  foreign key (encounter_creature_id,campaign_id)
    references creature_compendium.encounter_creatures(id,campaign_id) on delete cascade
);
create table creature_compendium.encounter_gm_notes (
  encounter_id uuid primary key,
  campaign_id uuid not null references public.campaigns(id) on delete cascade,
  notes text not null default '',
  updated_at timestamptz not null default now(),
  foreign key (encounter_id,campaign_id)
    references creature_compendium.encounters(id,campaign_id) on delete cascade
);

create or replace function creature_compendium.validate_campaign_references()
returns trigger language plpgsql set search_path=''
as $$
declare referenced_campaign uuid;
begin
  if tg_table_name='creature_quest_links' then
    select campaign_id into referenced_campaign from public.world_pages where id=new.world_page_id;
    if referenced_campaign is distinct from new.campaign_id then
      raise exception 'Quest page must belong to the same campaign';
    end if;
  elsif tg_table_name='encounters' then
    if new.world_page_id is not null then
      select campaign_id into referenced_campaign from public.world_pages where id=new.world_page_id;
      if referenced_campaign is distinct from new.campaign_id then
        raise exception 'Encounter page must belong to the same campaign';
      end if;
    end if;
    if new.session_id is not null then
      select campaign_id into referenced_campaign from public.sessions where id=new.session_id;
      if referenced_campaign is distinct from new.campaign_id then
        raise exception 'Encounter session must belong to the same campaign';
      end if;
    end if;
  end if;
  return new;
end $$;
create trigger creature_quest_links_campaign_guard
  before insert or update on creature_compendium.creature_quest_links
  for each row execute function creature_compendium.validate_campaign_references();
create trigger creature_encounters_campaign_guard
  before insert or update on creature_compendium.encounters
  for each row execute function creature_compendium.validate_campaign_references();
revoke all on function creature_compendium.validate_campaign_references() from public, anon, authenticated;

alter table creature_compendium.creature_profiles enable row level security;
alter table creature_compendium.creature_profile_modifications enable row level security;
alter table creature_compendium.creature_quest_links enable row level security;
alter table creature_compendium.encounters enable row level security;
alter table creature_compendium.encounter_creatures enable row level security;
alter table creature_compendium.encounter_creature_gm_state enable row level security;
alter table creature_compendium.encounter_gm_notes enable row level security;

create policy creature_profiles_read on creature_compendium.creature_profiles
  for select to authenticated
  using (app_private.can_view_campaign_record(campaign_id,visibility));
create policy creature_profiles_insert_gm on creature_compendium.creature_profiles
  for insert to authenticated
  with check (app_private.current_campaign_role(campaign_id)='gm' and created_by=(select auth.uid()));
create policy creature_profiles_update_gm on creature_compendium.creature_profiles
  for update to authenticated
  using (app_private.current_campaign_role(campaign_id)='gm')
  with check (app_private.current_campaign_role(campaign_id)='gm');
create policy creature_profiles_delete_gm on creature_compendium.creature_profiles
  for delete to authenticated using (app_private.current_campaign_role(campaign_id)='gm');

create policy creature_profile_modifications_read on creature_compendium.creature_profile_modifications
  for select to authenticated
  using (app_private.current_campaign_role(campaign_id)='gm');
create policy creature_profile_modifications_insert_gm on creature_compendium.creature_profile_modifications
  for insert to authenticated
  with check (app_private.current_campaign_role(campaign_id)='gm' and created_by=(select auth.uid()));
create policy creature_profile_modifications_update_gm on creature_compendium.creature_profile_modifications
  for update to authenticated
  using (app_private.current_campaign_role(campaign_id)='gm')
  with check (app_private.current_campaign_role(campaign_id)='gm');
create policy creature_profile_modifications_delete_gm on creature_compendium.creature_profile_modifications
  for delete to authenticated using (app_private.current_campaign_role(campaign_id)='gm');

create policy creature_quest_links_read_gm on creature_compendium.creature_quest_links
  for select to authenticated using (app_private.current_campaign_role(campaign_id)='gm');
create policy creature_quest_links_insert_gm on creature_compendium.creature_quest_links
  for insert to authenticated
  with check (app_private.current_campaign_role(campaign_id)='gm' and created_by=(select auth.uid()));
create policy creature_quest_links_update_gm on creature_compendium.creature_quest_links
  for update to authenticated
  using (app_private.current_campaign_role(campaign_id)='gm')
  with check (app_private.current_campaign_role(campaign_id)='gm');
create policy creature_quest_links_delete_gm on creature_compendium.creature_quest_links
  for delete to authenticated using (app_private.current_campaign_role(campaign_id)='gm');

create policy creature_encounters_read on creature_compendium.encounters
  for select to authenticated
  using (app_private.can_view_campaign_record(campaign_id,visibility));
create policy creature_encounters_insert_gm on creature_compendium.encounters
  for insert to authenticated
  with check (app_private.current_campaign_role(campaign_id)='gm' and created_by=(select auth.uid()));
create policy creature_encounters_update_gm on creature_compendium.encounters
  for update to authenticated
  using (app_private.current_campaign_role(campaign_id)='gm')
  with check (app_private.current_campaign_role(campaign_id)='gm');
create policy creature_encounters_delete_gm on creature_compendium.encounters
  for delete to authenticated using (app_private.current_campaign_role(campaign_id)='gm');

create policy encounter_creatures_read_roster on creature_compendium.encounter_creatures
  for select to authenticated
  using (
    app_private.current_campaign_role(campaign_id)='gm'
    or (visible_to_players and exists (
      select 1 from creature_compendium.encounters e
      where e.id=encounter_id and e.campaign_id=encounter_creatures.campaign_id
        and app_private.can_view_campaign_record(e.campaign_id,e.visibility)
    ))
  );
create policy encounter_creatures_insert_gm on creature_compendium.encounter_creatures
  for insert to authenticated
  with check (app_private.current_campaign_role(campaign_id)='gm');
create policy encounter_creatures_update_gm on creature_compendium.encounter_creatures
  for update to authenticated
  using (app_private.current_campaign_role(campaign_id)='gm')
  with check (app_private.current_campaign_role(campaign_id)='gm');
create policy encounter_creatures_delete_gm on creature_compendium.encounter_creatures
  for delete to authenticated using (app_private.current_campaign_role(campaign_id)='gm');

create policy encounter_creature_gm_state_read_gm on creature_compendium.encounter_creature_gm_state
  for select to authenticated using (app_private.current_campaign_role(campaign_id)='gm');
create policy encounter_creature_gm_state_insert_gm on creature_compendium.encounter_creature_gm_state
  for insert to authenticated with check (app_private.current_campaign_role(campaign_id)='gm');
create policy encounter_creature_gm_state_update_gm on creature_compendium.encounter_creature_gm_state
  for update to authenticated using (app_private.current_campaign_role(campaign_id)='gm')
  with check (app_private.current_campaign_role(campaign_id)='gm');
create policy encounter_creature_gm_state_delete_gm on creature_compendium.encounter_creature_gm_state
  for delete to authenticated using (app_private.current_campaign_role(campaign_id)='gm');
create policy encounter_gm_notes_read_gm on creature_compendium.encounter_gm_notes
  for select to authenticated using (app_private.current_campaign_role(campaign_id)='gm');
create policy encounter_gm_notes_insert_gm on creature_compendium.encounter_gm_notes
  for insert to authenticated with check (app_private.current_campaign_role(campaign_id)='gm');
create policy encounter_gm_notes_update_gm on creature_compendium.encounter_gm_notes
  for update to authenticated using (app_private.current_campaign_role(campaign_id)='gm')
  with check (app_private.current_campaign_role(campaign_id)='gm');
create policy encounter_gm_notes_delete_gm on creature_compendium.encounter_gm_notes
  for delete to authenticated using (app_private.current_campaign_role(campaign_id)='gm');

grant select,insert,update,delete on all tables in schema creature_compendium to authenticated;
alter default privileges in schema creature_compendium
  grant select,insert,update,delete on tables to authenticated;
