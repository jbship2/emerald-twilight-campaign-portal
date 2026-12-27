create table if not exists public.campaign_quests (
  id uuid primary key default gen_random_uuid(),
  campaign_id uuid not null references public.campaigns(id) on delete cascade,
  world_page_id uuid null references public.world_pages(id) on delete set null,
  parent_quest_id uuid null,
  title text not null check (length(btrim(title)) between 1 and 160),
  summary text not null default '',
  details text not null default '',
  status text not null default 'not_started' check (status in ('not_started','active','blocked','completed','failed','on_hold')),
  visibility public.content_visibility not null default 'gm',
  sort_order integer not null default 0,
  created_by uuid not null references auth.users(id),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (id,campaign_id),
  constraint campaign_quests_parent_same_campaign_fk
    foreign key (parent_quest_id,campaign_id)
    references public.campaign_quests(id,campaign_id) on delete set null
);
create index if not exists campaign_quests_campaign_status_idx
  on public.campaign_quests(campaign_id,status,sort_order);
alter table public.campaign_quests enable row level security;
grant select,insert,update,delete on public.campaign_quests to authenticated;
drop policy if exists campaign_quests_read_by_visibility on public.campaign_quests;
create policy campaign_quests_read_by_visibility on public.campaign_quests
  for select to authenticated using (app_private.can_view_campaign_record(campaign_id,visibility));
drop policy if exists campaign_quests_manage_gm on public.campaign_quests;
create policy campaign_quests_manage_gm on public.campaign_quests
  for all to authenticated using (app_private.current_campaign_role(campaign_id)='gm')
  with check (app_private.current_campaign_role(campaign_id)='gm' and created_by=(select auth.uid()));

create table if not exists public.quest_objectives (
  id uuid primary key default gen_random_uuid(),
  campaign_id uuid not null,
  quest_id uuid not null,
  title text not null check (length(btrim(title)) between 1 and 180),
  description text not null default '',
  status text not null default 'pending' check (status in ('pending','in_progress','completed','failed','skipped')),
  is_optional boolean not null default false,
  sort_order integer not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  foreign key (quest_id,campaign_id)
    references public.campaign_quests(id,campaign_id) on delete cascade
);
create index if not exists quest_objectives_quest_order_idx
  on public.quest_objectives(campaign_id,quest_id,sort_order);
alter table public.quest_objectives enable row level security;
grant select,insert,update,delete on public.quest_objectives to authenticated;
drop policy if exists quest_objectives_read_by_quest_visibility on public.quest_objectives;
create policy quest_objectives_read_by_quest_visibility on public.quest_objectives
  for select to authenticated using (
    exists (select 1 from public.campaign_quests q
      where q.id=quest_objectives.quest_id and q.campaign_id=quest_objectives.campaign_id
      and app_private.can_view_campaign_record(q.campaign_id,q.visibility))
  );
drop policy if exists quest_objectives_manage_gm on public.quest_objectives;
create policy quest_objectives_manage_gm on public.quest_objectives
  for all to authenticated using (app_private.current_campaign_role(campaign_id)='gm')
  with check (app_private.current_campaign_role(campaign_id)='gm');

create table if not exists public.faction_influence (
  campaign_id uuid not null references public.campaigns(id) on delete cascade,
  faction_page_id uuid not null references public.world_pages(id) on delete cascade,
  influence_score integer not null default 0 check (influence_score between -100 and 100),
  public_summary text not null default '',
  gm_notes text not null default '',
  visibility public.content_visibility not null default 'gm',
  updated_by uuid not null references auth.users(id),
  updated_at timestamptz not null default now(),
  primary key (campaign_id,faction_page_id)
);
create index if not exists faction_influence_campaign_score_idx
  on public.faction_influence(campaign_id,influence_score desc);
alter table public.faction_influence enable row level security;
grant select,insert,update,delete on public.faction_influence to authenticated;
drop policy if exists faction_influence_read_by_visibility on public.faction_influence;
create policy faction_influence_read_by_visibility on public.faction_influence
  for select to authenticated using (app_private.can_view_campaign_record(campaign_id,visibility));
drop policy if exists faction_influence_manage_gm on public.faction_influence;
create policy faction_influence_manage_gm on public.faction_influence
  for all to authenticated using (app_private.current_campaign_role(campaign_id)='gm')
  with check (app_private.current_campaign_role(campaign_id)='gm' and updated_by=(select auth.uid()));

comment on table public.campaign_quests is 'Campaign quest and story-arc progression. Visibility is enforced by campaign role and content visibility.';
comment on table public.quest_objectives is 'Ordered objectives belonging to campaign quests; reads inherit parent quest visibility.';
comment on table public.faction_influence is 'Campaign faction reputation/influence scores. Public summary and GM notes share row visibility; set GM visibility for confidential notes.';