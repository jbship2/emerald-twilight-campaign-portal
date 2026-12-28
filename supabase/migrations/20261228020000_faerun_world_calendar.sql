-- Store campaign chronology using the canonical Calendar of Harptos.
-- Existing timestamptz fields remain for record/audit compatibility and real-world scheduling;
-- the world_* fields are authoritative for in-game chronology.
do $$
declare t text;
begin
 foreach t in array array['calendar_events','campaign_world_events','sessions'] loop
  execute format('alter table public.%I
    add column world_year integer,
    add column world_month text,
    add column world_day integer,
    add column world_festival text,
    add column world_time text,
    add column campaign_day_number integer,
    add column world_end_year integer,
    add column world_end_month text,
    add column world_end_day integer,
    add column world_end_festival text,
    add column world_end_time text',t);
  execute format('alter table public.%I add constraint %I check (
    (world_year is null and world_month is null and world_day is null and world_festival is null)
    or (world_year between 1 and 9999 and (
      (world_month in (''Hammer'',''Alturiak'',''Ches'',''Tarsakh'',''Mirtul'',''Kythorn'',''Flamerule'',''Eleasis'',''Eleint'',''Marpenoth'',''Uktar'',''Nightal'') and world_day between 1 and 30 and world_festival is null)
      or (world_month is null and world_day is null and world_festival in (''Midwinter'',''Greengrass'',''Midsummer'',''Shieldmeet'',''Highharvestide'',''Feast of the Moon''))
    )))',t,t||'_world_date_valid');
  execute format('alter table public.%I add constraint %I check (
    (world_end_year is null and world_end_month is null and world_end_day is null and world_end_festival is null)
    or (world_end_year between 1 and 9999 and (
      (world_end_month in (''Hammer'',''Alturiak'',''Ches'',''Tarsakh'',''Mirtul'',''Kythorn'',''Flamerule'',''Eleasis'',''Eleint'',''Marpenoth'',''Uktar'',''Nightal'') and world_end_day between 1 and 30 and world_end_festival is null)
      or (world_end_month is null and world_end_day is null and world_end_festival in (''Midwinter'',''Greengrass'',''Midsummer'',''Shieldmeet'',''Highharvestide'',''Feast of the Moon''))
    )))',t,t||'_world_end_date_valid');
  execute format('alter table public.%I add constraint %I check (campaign_day_number is null or campaign_day_number > 0)',t,t||'_campaign_day_positive');
 end loop;
end $$;
create index calendar_events_world_date_idx on public.calendar_events(campaign_id,world_year,world_month,world_day);
create index campaign_world_events_world_date_idx on public.campaign_world_events(campaign_id,world_year,world_month,world_day);
create index sessions_world_date_idx on public.sessions(campaign_id,world_year,world_month,world_day);

alter table creature_compendium.encounters
 add column world_year integer,
 add column world_month text,
 add column world_day integer,
 add column world_festival text,
 add column world_time text,
 add column campaign_day_number integer,
 add column world_end_year integer,
 add column world_end_month text,
 add column world_end_day integer,
 add column world_end_festival text,
 add column world_end_time text;
alter table creature_compendium.encounters add constraint encounters_world_date_valid check (
 (world_year is null and world_month is null and world_day is null and world_festival is null)
 or (world_year between 1 and 9999 and (
  (world_month in ('Hammer','Alturiak','Ches','Tarsakh','Mirtul','Kythorn','Flamerule','Eleasis','Eleint','Marpenoth','Uktar','Nightal') and world_day between 1 and 30 and world_festival is null)
  or (world_month is null and world_day is null and world_festival in ('Midwinter','Greengrass','Midsummer','Shieldmeet','Highharvestide','Feast of the Moon'))
 ))
);
alter table creature_compendium.encounters add constraint encounters_world_end_date_valid check (
 (world_end_year is null and world_end_month is null and world_end_day is null and world_end_festival is null)
 or (world_end_year between 1 and 9999 and (
  (world_end_month in ('Hammer','Alturiak','Ches','Tarsakh','Mirtul','Kythorn','Flamerule','Eleasis','Eleint','Marpenoth','Uktar','Nightal') and world_end_day between 1 and 30 and world_end_festival is null)
  or (world_end_month is null and world_end_day is null and world_end_festival in ('Midwinter','Greengrass','Midsummer','Shieldmeet','Highharvestide','Feast of the Moon'))
 ))
);
alter table creature_compendium.encounters add constraint encounters_campaign_day_positive check (campaign_day_number is null or campaign_day_number > 0);
create index encounters_world_date_idx on creature_compendium.encounters(campaign_id,world_year,world_month,world_day);
comment on column creature_compendium.encounters.world_year is 'In-world Dalereckoning year; use Calendar of Harptos chronology for encounters.';

comment on column public.calendar_events.world_year is 'In-world Dalereckoning year; Calendar of Harptos chronology. Do not use real-world timestamps for campaign ordering.';
comment on column public.sessions.scheduled_at is 'Real-world table scheduling only. Use world_* columns for the in-game session date and time.';
comment on column public.campaign_world_events.starts_at is 'Legacy/system timestamp only. In-world event chronology is stored in world_* columns.';