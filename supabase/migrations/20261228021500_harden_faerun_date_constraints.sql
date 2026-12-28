alter table public.calendar_events drop constraint if exists calendar_events_world_date_valid;
alter table public.calendar_events add constraint calendar_events_world_date_valid check (
 (world_year is null and world_month is null and world_day is null and world_festival is null)
 or (world_year is not null and world_year between 1 and 9999 and (
  (world_month in ('Hammer','Alturiak','Ches','Tarsakh','Mirtul','Kythorn','Flamerule','Eleasis','Eleint','Marpenoth','Uktar','Nightal') and world_day between 1 and 30 and world_festival is null)
  or (world_month is null and world_day is null and world_festival in ('Midwinter','Greengrass','Midsummer','Shieldmeet','Highharvestide','Feast of the Moon'))
 ))
);
alter table public.calendar_events drop constraint if exists calendar_events_world_end_date_valid;
alter table public.calendar_events add constraint calendar_events_world_end_date_valid check (
 (world_end_year is null and world_end_month is null and world_end_day is null and world_end_festival is null)
 or (world_end_year is not null and world_end_year between 1 and 9999 and (
  (world_end_month in ('Hammer','Alturiak','Ches','Tarsakh','Mirtul','Kythorn','Flamerule','Eleasis','Eleint','Marpenoth','Uktar','Nightal') and world_end_day between 1 and 30 and world_end_festival is null)
  or (world_end_month is null and world_end_day is null and world_end_festival in ('Midwinter','Greengrass','Midsummer','Shieldmeet','Highharvestide','Feast of the Moon'))
 ))
);
alter table public.campaign_world_events drop constraint if exists campaign_world_events_world_date_valid;
alter table public.campaign_world_events add constraint campaign_world_events_world_date_valid check (
 (world_year is null and world_month is null and world_day is null and world_festival is null)
 or (world_year is not null and world_year between 1 and 9999 and (
  (world_month in ('Hammer','Alturiak','Ches','Tarsakh','Mirtul','Kythorn','Flamerule','Eleasis','Eleint','Marpenoth','Uktar','Nightal') and world_day between 1 and 30 and world_festival is null)
  or (world_month is null and world_day is null and world_festival in ('Midwinter','Greengrass','Midsummer','Shieldmeet','Highharvestide','Feast of the Moon'))
 ))
);
alter table public.campaign_world_events drop constraint if exists campaign_world_events_world_end_date_valid;
alter table public.campaign_world_events add constraint campaign_world_events_world_end_date_valid check (
 (world_end_year is null and world_end_month is null and world_end_day is null and world_end_festival is null)
 or (world_end_year is not null and world_end_year between 1 and 9999 and (
  (world_end_month in ('Hammer','Alturiak','Ches','Tarsakh','Mirtul','Kythorn','Flamerule','Eleasis','Eleint','Marpenoth','Uktar','Nightal') and world_end_day between 1 and 30 and world_end_festival is null)
  or (world_end_month is null and world_end_day is null and world_end_festival in ('Midwinter','Greengrass','Midsummer','Shieldmeet','Highharvestide','Feast of the Moon'))
 ))
);
alter table public.sessions drop constraint if exists sessions_world_date_valid;
alter table public.sessions add constraint sessions_world_date_valid check (
 (world_year is null and world_month is null and world_day is null and world_festival is null)
 or (world_year is not null and world_year between 1 and 9999 and (
  (world_month in ('Hammer','Alturiak','Ches','Tarsakh','Mirtul','Kythorn','Flamerule','Eleasis','Eleint','Marpenoth','Uktar','Nightal') and world_day between 1 and 30 and world_festival is null)
  or (world_month is null and world_day is null and world_festival in ('Midwinter','Greengrass','Midsummer','Shieldmeet','Highharvestide','Feast of the Moon'))
 ))
);
alter table public.sessions drop constraint if exists sessions_world_end_date_valid;
alter table public.sessions add constraint sessions_world_end_date_valid check (
 (world_end_year is null and world_end_month is null and world_end_day is null and world_end_festival is null)
 or (world_end_year is not null and world_end_year between 1 and 9999 and (
  (world_end_month in ('Hammer','Alturiak','Ches','Tarsakh','Mirtul','Kythorn','Flamerule','Eleasis','Eleint','Marpenoth','Uktar','Nightal') and world_end_day between 1 and 30 and world_end_festival is null)
  or (world_end_month is null and world_end_day is null and world_end_festival in ('Midwinter','Greengrass','Midsummer','Shieldmeet','Highharvestide','Feast of the Moon'))
 ))
);
alter table creature_compendium.encounters drop constraint if exists encounters_world_date_valid;
alter table creature_compendium.encounters add constraint encounters_world_date_valid check (
 (world_year is null and world_month is null and world_day is null and world_festival is null)
 or (world_year is not null and world_year between 1 and 9999 and (
  (world_month in ('Hammer','Alturiak','Ches','Tarsakh','Mirtul','Kythorn','Flamerule','Eleasis','Eleint','Marpenoth','Uktar','Nightal') and world_day between 1 and 30 and world_festival is null)
  or (world_month is null and world_day is null and world_festival in ('Midwinter','Greengrass','Midsummer','Shieldmeet','Highharvestide','Feast of the Moon'))
 ))
);
alter table creature_compendium.encounters drop constraint if exists encounters_world_end_date_valid;
alter table creature_compendium.encounters add constraint encounters_world_end_date_valid check (
 (world_end_year is null and world_end_month is null and world_end_day is null and world_end_festival is null)
 or (world_end_year is not null and world_end_year between 1 and 9999 and (
  (world_end_month in ('Hammer','Alturiak','Ches','Tarsakh','Mirtul','Kythorn','Flamerule','Eleasis','Eleint','Marpenoth','Uktar','Nightal') and world_end_day between 1 and 30 and world_end_festival is null)
  or (world_end_month is null and world_end_day is null and world_end_festival in ('Midwinter','Greengrass','Midsummer','Shieldmeet','Highharvestide','Feast of the Moon'))
 ))
);
