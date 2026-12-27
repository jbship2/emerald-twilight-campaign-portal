create table public.campaign_information (
  id uuid primary key default gen_random_uuid(),
  campaign_id uuid not null references public.campaigns(id) on delete cascade,
  source_record_url text,
  title text not null,
  player_text text not null default '',
  information_type text not null default 'Rumor' check (information_type in ('Rumor','Lead','Local Knowledge','False Information','Plot Clue','Background')),
  reliability text not null default 'Unknown' check (reliability in ('Unknown','Low','Moderate','High','Confirmed')),
  availability text not null default 'Always' check (availability in ('Always','Limited','Conditional','Expired')),
  related_location_url text,
  related_npc_url text,
  released_at timestamptz,
  created_by uuid not null references auth.users(id),
  updated_by uuid references auth.users(id),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint campaign_information_id_campaign_unique unique (id,campaign_id),
  constraint campaign_information_source_unique unique (campaign_id,source_record_url)
);
create table public.campaign_information_gm_notes (
  information_id uuid primary key,
  campaign_id uuid not null references public.campaigns(id) on delete cascade,
  gm_notes text not null default '',
  source_location_url text,
  source_npc_url text,
  related_operation text not null default '',
  canon_status text not null default 'Draft' check (canon_status in ('Canonical','Active Development','Draft','Needs Review','Archived')),
  in_play boolean not null default false,
  player_knowledge text not null default 'Unknown to Players' check (player_knowledge in ('Unknown to Players','Possible Knowledge','Known')),
  updated_by uuid references auth.users(id),
  updated_at timestamptz not null default now(),
  constraint campaign_information_gm_notes_parent_fk foreign key (information_id,campaign_id)
    references public.campaign_information(id,campaign_id) on delete cascade
);
create index campaign_information_campaign_idx on public.campaign_information(campaign_id,updated_at desc);
create index campaign_information_release_idx on public.campaign_information(campaign_id,released_at) where released_at is not null;
alter table public.campaign_information enable row level security;
alter table public.campaign_information_gm_notes enable row level security;
grant select,insert,update,delete on public.campaign_information to authenticated;
grant select,insert,update,delete on public.campaign_information_gm_notes to authenticated;
create policy campaign_information_read_gm_or_released on public.campaign_information
 for select to authenticated using (
  app_private.current_campaign_role(campaign_id) = 'gm'
  or (released_at is not null and availability <> 'Expired')
 );
create policy campaign_information_insert_gm on public.campaign_information
 for insert to authenticated with check (
  app_private.current_campaign_role(campaign_id) = 'gm' and created_by = (select auth.uid())
 );
create policy campaign_information_update_gm on public.campaign_information
 for update to authenticated using (app_private.current_campaign_role(campaign_id) = 'gm')
 with check (app_private.current_campaign_role(campaign_id) = 'gm' and updated_by = (select auth.uid()));
create policy campaign_information_delete_gm on public.campaign_information
 for delete to authenticated using (app_private.current_campaign_role(campaign_id) = 'gm');
create policy campaign_information_gm_notes_read_gm on public.campaign_information_gm_notes
 for select to authenticated using (app_private.current_campaign_role(campaign_id) = 'gm');
create policy campaign_information_gm_notes_insert_gm on public.campaign_information_gm_notes
 for insert to authenticated with check (
  app_private.current_campaign_role(campaign_id) = 'gm' and updated_by = (select auth.uid())
 );
create policy campaign_information_gm_notes_update_gm on public.campaign_information_gm_notes
 for update to authenticated using (app_private.current_campaign_role(campaign_id) = 'gm')
 with check (app_private.current_campaign_role(campaign_id) = 'gm' and updated_by = (select auth.uid()));
create policy campaign_information_gm_notes_delete_gm on public.campaign_information_gm_notes
 for delete to authenticated using (app_private.current_campaign_role(campaign_id) = 'gm');
with seed(source_record_url,title,player_text,information_type,reliability,availability,related_location_url,related_npc_url) as (
 values ('https://app.notion.com/p/3f59adefc4be81118e3dd0621827234b', 'Greenhollow''s Council Still Meets—But No Longer Decides', '', 'Plot Clue', 'Moderate', 'Conditional', '', ''),
('https://app.notion.com/p/3f59adefc4be812fbdb1d55af5078912', 'The Wardens Saved Three Fords', '', 'Background', 'High', 'Conditional', '', ''),
('https://app.notion.com/p/3f59adefc4be8133b5ccc8eda0dc3a20', 'Caravans Are Going Missing Near Alderwash', '', 'Rumor', 'Moderate', 'Limited', '', ''),
('https://app.notion.com/p/3f59adefc4be8186bd6ae04de54aa1c7', 'Briar Glen Has Never Been Safer', '', 'Rumor', 'High', 'Limited', '', ''),
('https://app.notion.com/p/3f59adefc4be819784aee4e9a9cbd8c8', 'A New Road Garrison Is Recording Travelers', '', 'Lead', 'Moderate', 'Limited', '', ''),
('https://app.notion.com/p/3f59adefc4be81ddbbc0eb5280c51d08', 'Green Lights at Hollow Lantern', '', 'Plot Clue', 'Low', 'Conditional', '', ''),
('https://app.notion.com/p/3d39adefc4be8100b598c0d14babf7dd', 'Elira Moss knows which patrons are worth listening to', '', 'Local Knowledge', 'Moderate', 'Conditional', '', ''),
('https://app.notion.com/p/3d39adefc4be81559ec9f0c78c965025', 'The Beached Leviathan hears more than it repeats', '', 'Rumor', 'Moderate', 'Always', '', ''),
('https://app.notion.com/p/3d39adefc4be8161aac0d5e7cbd25991', 'Unusual metal orders may indicate changing demand in Neverwinter', '', 'Lead', 'Moderate', 'Always', '', ''),
('https://app.notion.com/p/3d39adefc4be8185a4a3cc1e09bf5680', 'Dockside suppliers hear about arrivals before most people do', '', 'Local Knowledge', 'Moderate', 'Limited', '', ''),
('https://app.notion.com/p/3d39adefc4be81b18376fb6660df43de', 'The Adventurer''s Guild notice board changes with the city''s needs', '', 'Local Knowledge', 'High', 'Always', '', '')
), upserted as (
 insert into public.campaign_information(campaign_id,source_record_url,title,player_text,information_type,reliability,availability,related_location_url,related_npc_url,created_by,updated_by)
 select 'c3044011-b783-4dcf-9f14-667931a833d4'::uuid,s.source_record_url,s.title,s.player_text,s.information_type,s.reliability,s.availability,s.related_location_url,s.related_npc_url,'6958938b-42de-405f-8547-215f12ae62e3'::uuid,'6958938b-42de-405f-8547-215f12ae62e3'::uuid from seed s
 on conflict(campaign_id,source_record_url) do update set title=excluded.title,information_type=excluded.information_type,reliability=excluded.reliability,availability=excluded.availability,related_location_url=excluded.related_location_url,related_npc_url=excluded.related_npc_url,updated_at=now()
 returning id,campaign_id,source_record_url
)
insert into public.campaign_information_gm_notes(information_id,campaign_id,gm_notes,source_location_url,source_npc_url,related_operation,canon_status,in_play,player_knowledge,updated_by)
select u.id,u.campaign_id,s.gm_notes,s.source_location_url,s.source_npc_url,s.related_operation,s.canon_status,s.in_play,s.player_knowledge,'6958938b-42de-405f-8547-215f12ae62e3'::uuid
from upserted u join (values ('https://app.notion.com/p/3f59adefc4be81118e3dd0621827234b', 'Late-stage rumor. A trader or displaced local explains that Greenhollow is prosperous and orderly, but security decisions are made by the Warden captain before the council convenes. Avoid making residents uniformly miserable or openly hostile; many support the system. Release only when the party is positioned to encounter Stage 5 regional integration.', '', '', 'SILENT CROWN', 'Active Development', false, 'Unknown to Players'),
('https://app.notion.com/p/3f59adefc4be812fbdb1d55af5078912', 'Publicly favorable announcement after the crossing crisis. Deliver through a town crier, posted notice, caravan gossip, or grateful merchant. The Wardens'' rescue is real; the hidden context is their role in arranging the crisis. Release after the Three Fords incident or when the party reaches a larger settlement.', '', '', 'SILENT CROWN', 'Active Development', false, 'Possible Knowledge'),
('https://app.notion.com/p/3f59adefc4be8133b5ccc8eda0dc3a20', 'Player-facing: overheard at an inn, wagon yard, or roadside camp. ''Three wagons in a tenday, and not one driver can agree how many attackers there were.'' Truth: manufactured bandit pressure at Alderwash. Release early on the Neverwinter–Phandalin road. If investigated, point toward Alderwash rather than naming the Wardens.', '', '', 'SILENT CROWN', 'Active Development', false, 'Possible Knowledge'),
('https://app.notion.com/p/3f59adefc4be8186bd6ae04de54aa1c7', 'A positive, sincere rumor that prevents the Warden plot from feeling one-sided. Locals report safer timber shipments and better trade, while dissenters mention registration lists and restricted forest tracks. Release when the party is near Briar Glen or speaking to northbound merchants.', '', '', 'SILENT CROWN', 'Active Development', false, 'Possible Knowledge'),
('https://app.notion.com/p/3f59adefc4be819784aee4e9a9cbd8c8', 'A caravan guard, courier, or merchant reports that Warden''s Mile records names, destinations, cargo, and travel companions. Recording may be presented as a practical security measure. The clue becomes significant only when compared with similar practices elsewhere. Release after the party has encountered established Warden protection.', '', '', 'SILENT CROWN', 'Active Development', false, 'Possible Knowledge'),
('https://app.notion.com/p/3f59adefc4be81ddbbc0eb5280c51d08', 'Rumor is unverified and should not confirm a plague or conspiracy. Sources include pilgrims, shrine visitors, and a peddler. Differentiate ordinary superstition from the optional magical evidence inside the shrine hamlet. Release when the party is near Hollow Lantern or hears several travelers discussing unusual livestock sickness.', '', '', 'SILENT CROWN; Emerald Twilight plague-magic thread', 'Active Development', false, 'Unknown to Players'),
('https://app.notion.com/p/3d39adefc4be8100b598c0d14babf7dd', 'Elira can identify useful contacts, habitual liars, and people carrying fresh information. She does not automatically know whether a rumor is true.', 'https://app.notion.com/p/3c99adefc4be816f81abd4327af56d8a', 'https://app.notion.com/p/3d39adefc4be81e7b2adee34669df5f2', '', 'Active Development', true, 'Unknown to Players'),
('https://app.notion.com/p/3d39adefc4be81559ec9f0c78c965025', 'Harrag knows the tavern attracts sailors, adventurers, and travelers carrying regional news. Use this as a flexible source rather than a guaranteed clue. Specific claims should be created as separate entries.', 'https://app.notion.com/p/3c99adefc4be816f81abd4327af56d8a', 'https://app.notion.com/p/3d39adefc4be81598d2cc93b1111fec8', '', 'Active Development', true, 'Possible Knowledge'),
('https://app.notion.com/p/3d39adefc4be8161aac0d5e7cbd25991', 'Brom may notice unusual quantities, repeated specifications, or suspicious bulk requests. Do not connect these purchases to the Emerald Court unless campaign events establish that connection.', 'https://app.notion.com/p/3ce9adefc4be813093cdcdebd6780dc0', '', '', 'Active Development', true, 'Unknown to Players'),
('https://app.notion.com/p/3d39adefc4be8185a4a3cc1e09bf5680', 'Torven can provide practical information about ships, cargo, shortages, travelers, and changing dock activity. Specific information should be generated as separate rumors or leads when used.', '', 'https://app.notion.com/p/3d39adefc4be8187b7a6c4143f1af010', '', 'Active Development', true, 'Unknown to Players'),
('https://app.notion.com/p/3d39adefc4be81b18376fb6660df43de', 'Marra can provide current contracts, missing-person notices, expedition opportunities, and warnings. Individual notices should be tracked separately when they become actionable.', '', 'https://app.notion.com/p/3d39adefc4be815fa3ebefe1084ed488', '', 'Active Development', true, 'Possible Knowledge')) as s(source_record_url,gm_notes,source_location_url,source_npc_url,related_operation,canon_status,in_play,player_knowledge) on s.source_record_url=u.source_record_url
on conflict(information_id) do update set gm_notes=excluded.gm_notes,source_location_url=excluded.source_location_url,source_npc_url=excluded.source_npc_url,related_operation=excluded.related_operation,canon_status=excluded.canon_status,in_play=excluded.in_play,player_knowledge=excluded.player_knowledge,updated_by=excluded.updated_by,updated_at=now();
comment on table public.campaign_information is 'Player-facing campaign rumors and information; unreleased entries remain GM-only through RLS.';
comment on table public.campaign_information_gm_notes is 'Private rumor provenance, canon status, player knowledge, operations, and GM notes.';
