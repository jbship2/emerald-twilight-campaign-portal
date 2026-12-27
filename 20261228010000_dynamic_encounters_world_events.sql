create table public.campaign_world_events (
 id uuid primary key default gen_random_uuid(), campaign_id uuid not null references public.campaigns(id) on delete cascade,
 title text not null, event_type text not null default 'regional' check(event_type in ('regional','faction','political','environmental','mysterious','travel','crisis','encounter')),
 region_name text not null default '', terrain text not null default '', location_page_id uuid,
 visibility public.content_visibility not null default 'gm',
 starts_at timestamptz, ends_at timestamptz, status text not null default 'planned' check(status in ('planned','active','resolved','cancelled')),
 severity integer not null default 2 check(severity between 1 and 5),
 encounter_difficulty text not null default 'moderate' check(encounter_difficulty in ('trivial','easy','moderate','hard','deadly')),
 encounter_frequency text not null default 'occasional' check(encounter_frequency in ('rare','occasional','frequent','constant')),
 player_summary text not null default '', trigger_conditions text not null default '',
 related_quest_id uuid, related_faction_page_id uuid, related_information_id uuid, related_encounter_id uuid,
 created_by uuid not null references auth.users(id), updated_by uuid references auth.users(id),
 created_at timestamptz not null default now(), updated_at timestamptz not null default now(),
 constraint campaign_world_events_id_campaign_unique unique(id,campaign_id),
 constraint campaign_world_events_location_campaign_fk foreign key(location_page_id,campaign_id) references public.world_pages(id,campaign_id),
 constraint campaign_world_events_quest_campaign_fk foreign key(related_quest_id,campaign_id) references public.campaign_quests(id,campaign_id),
 constraint campaign_world_events_faction_campaign_fk foreign key(related_faction_page_id,campaign_id) references public.world_pages(id,campaign_id),
 constraint campaign_world_events_information_campaign_fk foreign key(related_information_id,campaign_id) references public.campaign_information(id,campaign_id)
);
alter table public.calendar_events add column world_event_id uuid references public.campaign_world_events(id) on delete set null;
create unique index calendar_events_world_event_unique on public.calendar_events(world_event_id) where world_event_id is not null;

create table public.campaign_world_event_gm_notes (
 event_id uuid primary key, campaign_id uuid not null references public.campaigns(id) on delete cascade,
 gm_notes text not null default '', hidden_triggers text not null default '', consequences text not null default '', source_notes text not null default '',
 updated_by uuid references auth.users(id), updated_at timestamptz not null default now(),
 constraint campaign_world_event_gm_notes_parent_fk foreign key(event_id,campaign_id) references public.campaign_world_events(id,campaign_id) on delete cascade
);
create index campaign_world_events_campaign_status_idx on public.campaign_world_events(campaign_id,status,starts_at);
create index campaign_world_events_location_idx on public.campaign_world_events(campaign_id,location_page_id);
create index campaign_world_events_quest_idx on public.campaign_world_events(campaign_id,related_quest_id) where related_quest_id is not null;
create index campaign_world_events_faction_idx on public.campaign_world_events(campaign_id,related_faction_page_id) where related_faction_page_id is not null;
alter table public.campaign_world_events enable row level security;
alter table public.campaign_world_event_gm_notes enable row level security;
grant select,insert,update,delete on public.campaign_world_events to authenticated;
grant select,insert,update,delete on public.campaign_world_event_gm_notes to authenticated;
create policy campaign_world_events_read_gm_or_released on public.campaign_world_events for select to authenticated using (
 app_private.current_campaign_role(campaign_id)='gm' or (visibility in ('public','members') and status in ('active','resolved'))
);
create policy campaign_world_events_insert_gm on public.campaign_world_events for insert to authenticated with check(app_private.current_campaign_role(campaign_id)='gm' and created_by=(select auth.uid()));
create policy campaign_world_events_update_gm on public.campaign_world_events for update to authenticated using(app_private.current_campaign_role(campaign_id)='gm') with check(app_private.current_campaign_role(campaign_id)='gm' and updated_by=(select auth.uid()));
create policy campaign_world_events_delete_gm on public.campaign_world_events for delete to authenticated using(app_private.current_campaign_role(campaign_id)='gm');
create policy campaign_world_event_gm_notes_read_gm on public.campaign_world_event_gm_notes for select to authenticated using(app_private.current_campaign_role(campaign_id)='gm');
create policy campaign_world_event_gm_notes_insert_gm on public.campaign_world_event_gm_notes for insert to authenticated with check(app_private.current_campaign_role(campaign_id)='gm' and updated_by=(select auth.uid()));
create policy campaign_world_event_gm_notes_update_gm on public.campaign_world_event_gm_notes for update to authenticated using(app_private.current_campaign_role(campaign_id)='gm') with check(app_private.current_campaign_role(campaign_id)='gm' and updated_by=(select auth.uid()));
create policy campaign_world_event_gm_notes_delete_gm on public.campaign_world_event_gm_notes for delete to authenticated using(app_private.current_campaign_role(campaign_id)='gm');
comment on table public.campaign_world_events is 'Living campaign events and regional encounter hooks; player visibility is gated by status, visibility, and RLS.';
comment on table public.campaign_world_event_gm_notes is 'Private triggers, consequences, provenance, and GM notes for living campaign events.';