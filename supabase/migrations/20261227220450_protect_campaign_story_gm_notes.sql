alter table public.campaign_quests rename column details to public_details;
alter table public.campaign_quests drop constraint if exists campaign_quests_parent_same_campaign_fk;
alter table public.campaign_quests add constraint campaign_quests_parent_same_campaign_fk
  foreign key (parent_quest_id,campaign_id)
  references public.campaign_quests(id,campaign_id) on delete cascade;
create table if not exists public.campaign_quest_gm_notes (
  campaign_id uuid not null,
  quest_id uuid not null,
  gm_notes text not null default '',
  updated_by uuid not null references auth.users(id),
  updated_at timestamptz not null default now(),
  primary key (campaign_id,quest_id),
  foreign key (quest_id,campaign_id) references public.campaign_quests(id,campaign_id) on delete cascade
);
alter table public.faction_influence drop column if exists gm_notes;
create table if not exists public.faction_influence_gm_notes (
  campaign_id uuid not null references public.campaigns(id) on delete cascade,
  faction_page_id uuid not null references public.world_pages(id) on delete cascade,
  gm_notes text not null default '',
  updated_by uuid not null references auth.users(id),
  updated_at timestamptz not null default now(),
  primary key (campaign_id,faction_page_id),
  foreign key (campaign_id,faction_page_id)
    references public.faction_influence(campaign_id,faction_page_id) on delete cascade
);
alter table public.campaign_quest_gm_notes enable row level security;
alter table public.faction_influence_gm_notes enable row level security;
grant select,insert,update,delete on public.campaign_quest_gm_notes to authenticated;
grant select,insert,update,delete on public.faction_influence_gm_notes to authenticated;
drop policy if exists campaign_quest_gm_notes_gm_only on public.campaign_quest_gm_notes;
create policy campaign_quest_gm_notes_gm_only on public.campaign_quest_gm_notes
 for all to authenticated using (app_private.current_campaign_role(campaign_id)='gm')
 with check (app_private.current_campaign_role(campaign_id)='gm' and updated_by=(select auth.uid()));
drop policy if exists faction_influence_gm_notes_gm_only on public.faction_influence_gm_notes;
create policy faction_influence_gm_notes_gm_only on public.faction_influence_gm_notes
 for all to authenticated using (app_private.current_campaign_role(campaign_id)='gm')
 with check (app_private.current_campaign_role(campaign_id)='gm' and updated_by=(select auth.uid()));