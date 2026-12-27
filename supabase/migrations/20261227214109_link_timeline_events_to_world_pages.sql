alter table public.calendar_events
  add column if not exists world_page_id uuid null
  references public.world_pages(id) on delete set null;

create index if not exists calendar_events_campaign_world_page_idx
  on public.calendar_events (campaign_id, world_page_id)
  where world_page_id is not null;

comment on column public.calendar_events.world_page_id is
  'Optional link to a campaign wiki record, quest, location, faction, NPC, or story arc. Visibility of the linked page remains controlled by world_pages RLS.';
