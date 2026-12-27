alter table public.calendar_events
 add column world_event_id uuid references public.campaign_world_events(id) on delete set null;
create unique index calendar_events_world_event_unique on public.calendar_events(world_event_id);