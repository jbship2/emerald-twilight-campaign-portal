alter table public.campaign_world_events
 add column related_npc_page_id uuid;
alter table public.campaign_world_events
 add constraint campaign_world_events_npc_campaign_fk
 foreign key (related_npc_page_id,campaign_id) references public.world_pages(id,campaign_id);
alter table public.campaign_world_events
 add constraint campaign_world_events_encounter_campaign_fk
 foreign key (related_encounter_id,campaign_id) references creature_compendium.encounters(id,campaign_id);
create index campaign_world_events_npc_idx on public.campaign_world_events(campaign_id,related_npc_page_id) where related_npc_page_id is not null;
create index campaign_world_events_encounter_idx on public.campaign_world_events(campaign_id,related_encounter_id) where related_encounter_id is not null;