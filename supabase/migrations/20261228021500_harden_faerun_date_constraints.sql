do $$
declare t text; sch text; nm text;
begin
 foreach sch,t in array array[
  ['public','calendar_events'],
  ['public','campaign_world_events'],
  ['public','sessions'],
  ['creature_compendium','encounters']
 ] loop
  nm:=t||'_world_date_valid';
  execute format('alter table %I.%I drop constraint if exists %I',sch,t,nm);
  execute format('alter table %I.%I add constraint %I check (
   (world_year is null and world_month is null and world_day is null and world_festival is null)
   or (world_year is not null and world_year between 1 and 9999 and (
    (world_month in (''Hammer'',''Alturiak'',''Ches'',''Tarsakh'',''Mirtul'',''Kythorn'',''Flamerule'',''Eleasis'',''Eleint'',''Marpenoth'',''Uktar'',''Nightal'') and world_day between 1 and 30 and world_festival is null)
    or (world_month is null and world_day is null and world_festival in (''Midwinter'',''Greengrass'',''Midsummer'',''Shieldmeet'',''Highharvestide'',''Feast of the Moon''))
   ))
  )',sch,t,nm);
  nm:=t||'_world_end_date_valid';
  execute format('alter table %I.%I drop constraint if exists %I',sch,t,nm);
  execute format('alter table %I.%I add constraint %I check (
   (world_end_year is null and world_end_month is null and world_end_day is null and world_end_festival is null)
   or (world_end_year is not null and world_end_year between 1 and 9999 and (
    (world_end_month in (''Hammer'',''Alturiak'',''Ches'',''Tarsakh'',''Mirtul'',''Kythorn'',''Flamerule'',''Eleasis'',''Eleint'',''Marpenoth'',''Uktar'',''Nightal'') and world_end_day between 1 and 30 and world_end_festival is null)
    or (world_end_month is null and world_end_day is null and world_end_festival in (''Midwinter'',''Greengrass'',''Midsummer'',''Shieldmeet'',''Highharvestide'',''Feast of the Moon''))
   ))
  )',sch,t,nm);
 end loop;
end $$;