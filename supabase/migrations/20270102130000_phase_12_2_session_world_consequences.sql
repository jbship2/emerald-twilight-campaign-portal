-- Phase 12.2: apply session consequences as one audited transaction.
-- Supports faction influence, regional-state updates, discoveries, and timeline entries.
create table public.session_outcome_effects (
  id uuid primary key default gen_random_uuid(),
  campaign_id uuid not null references public.campaigns(id) on delete cascade,
  outcome_id uuid not null references public.session_outcomes(id) on delete cascade,
  effect_kind text not null check (effect_kind in ('faction_influence','regional_state','discovery','timeline_event')),
  target_id uuid,
  before_snapshot jsonb,
  after_snapshot jsonb not null,
  effect_data jsonb not null default '{}'::jsonb,
  created_by uuid not null references auth.users(id),
  created_at timestamptz not null default now()
);
create index session_outcome_effects_outcome_idx
  on public.session_outcome_effects(campaign_id,outcome_id,created_at);

alter table public.session_outcome_effects enable row level security;
revoke all on table public.session_outcome_effects from public, anon, authenticated;
grant select on public.session_outcome_effects to authenticated;
create policy session_outcome_effects_read_gm
  on public.session_outcome_effects for select to authenticated
  using (app_private.current_campaign_role(campaign_id) = 'gm');

create or replace function public.apply_session_outcome_with_effects(
  p_campaign_id uuid,
  p_session_id uuid,
  p_quest_id uuid,
  p_objective_id uuid,
  p_outcome_text text,
  p_quest_status text default null,
  p_objective_status text default null,
  p_effects jsonb default '[]'::jsonb
) returns uuid
language plpgsql
security definer
set search_path = pg_catalog, public, app_private, auth
as $$
declare
  v_outcome_id uuid;
  v_session public.sessions%rowtype;
  v_effect jsonb;
  v_kind text;
  v_target_id uuid;
  v_before jsonb;
  v_after jsonb;
  v_details jsonb;
  v_delta integer;
  v_severity integer;
  v_active boolean;
  v_visibility public.content_visibility;
  v_title text;
  v_description text;
  v_page_id uuid;
  v_page_type text;
  v_discovery_type text;
  v_new_id uuid;
begin
  if app_private.current_campaign_role(p_campaign_id) is distinct from 'gm' then
    raise exception 'GM access is required to apply session consequences';
  end if;
  if jsonb_typeof(coalesce(p_effects,'[]'::jsonb)) <> 'array' then
    raise exception 'Session consequences must be supplied as an array';
  end if;
  if jsonb_array_length(coalesce(p_effects,'[]'::jsonb)) > 8 then
    raise exception 'A single session outcome may apply at most eight consequences';
  end if;
  select * into v_session
  from public.sessions
  where id = p_session_id and campaign_id = p_campaign_id
  for share;
  if not found then
    raise exception 'Session does not belong to this campaign';
  end if;

  -- Existing quest/objective status changes and the outcome audit record remain
  -- part of this same database transaction.
  v_outcome_id := public.apply_session_outcome(
    p_campaign_id,p_session_id,p_quest_id,p_objective_id,
    p_outcome_text,p_quest_status,p_objective_status
  );

  for v_effect in select value from jsonb_array_elements(coalesce(p_effects,'[]'::jsonb))
  loop
    v_kind := nullif(btrim(v_effect->>'kind'),'');
    v_before := null;
    v_after := null;
    v_details := v_effect;
    v_target_id := null;

    if v_kind = 'faction_influence' then
      v_page_id := nullif(v_effect->>'faction_page_id','')::uuid;
      v_delta := nullif(v_effect->>'delta','')::integer;
      if v_page_id is null or v_delta is null or v_delta < -100 or v_delta > 100 then
        raise exception 'Faction consequence requires a faction and an influence change between -100 and 100';
      end if;
      select page_type into v_page_type from public.world_pages
      where id=v_page_id and campaign_id=p_campaign_id;
      if not found or v_page_type not in ('faction','organization') then
        raise exception 'Select a faction or organization belonging to this campaign';
      end if;
      v_visibility := coalesce(nullif(v_effect->>'visibility',''),'gm')::public.content_visibility;
      select to_jsonb(fi) into v_before
      from public.faction_influence fi
      where fi.campaign_id=p_campaign_id and fi.faction_page_id=v_page_id
      for update;
      if v_before is null then
        insert into public.faction_influence
          (campaign_id,faction_page_id,influence_score,public_summary,visibility,updated_by)
        values (p_campaign_id,v_page_id,greatest(-100,least(100,v_delta)),
          coalesce(v_effect->>'public_summary',''),v_visibility,auth.uid());
      else
        update public.faction_influence fi
        set influence_score=greatest(-100,least(100,fi.influence_score+v_delta)),
            public_summary=case when v_effect ? 'public_summary' then coalesce(v_effect->>'public_summary','') else fi.public_summary end,
            visibility=case when v_effect ? 'visibility' then v_visibility else fi.visibility end,
            updated_by=auth.uid(),updated_at=now()
        where fi.campaign_id=p_campaign_id and fi.faction_page_id=v_page_id;
      end if;
      select to_jsonb(fi) into v_after from public.faction_influence fi
      where fi.campaign_id=p_campaign_id and fi.faction_page_id=v_page_id;
      v_target_id := v_page_id;

    elsif v_kind = 'regional_state' then
      v_target_id := nullif(v_effect->>'regional_state_id','')::uuid;
      if v_target_id is null then raise exception 'Select a regional condition for this consequence'; end if;
      select to_jsonb(rs) into v_before from public.campaign_regional_states rs
      where rs.id=v_target_id and rs.campaign_id=p_campaign_id for update;
      if v_before is null then raise exception 'Regional condition does not belong to this campaign'; end if;
      v_severity := nullif(v_effect->>'severity','')::integer;
      if v_severity is not null and (v_severity < 1 or v_severity > 5) then
        raise exception 'Regional severity must be between 1 and 5';
      end if;
      v_active := case when v_effect ? 'active' and nullif(v_effect->>'active','') is not null
        then (v_effect->>'active')::boolean else null end;
      update public.campaign_regional_states rs
      set severity=coalesce(v_severity,rs.severity),
          active=coalesce(v_active,rs.active),
          description=case when v_effect ? 'description' then coalesce(v_effect->>'description','') else rs.description end,
          world_year=coalesce(v_session.world_year,rs.world_year),
          world_month=case when v_session.world_year is not null then v_session.world_month else rs.world_month end,
          world_day=case when v_session.world_year is not null then v_session.world_day else rs.world_day end,
          world_festival=case when v_session.world_year is not null then v_session.world_festival else rs.world_festival end,
          updated_by=auth.uid(),updated_at=now()
      where rs.id=v_target_id and rs.campaign_id=p_campaign_id;
      select to_jsonb(rs) into v_after from public.campaign_regional_states rs
      where rs.id=v_target_id and rs.campaign_id=p_campaign_id;

    elsif v_kind = 'discovery' then
      v_title := nullif(btrim(v_effect->>'title'),'');
      if v_title is null then raise exception 'Discovery consequence requires a title'; end if;
      v_page_id := nullif(v_effect->>'world_page_id','')::uuid;
      if v_page_id is not null and not exists(select 1 from public.world_pages where id=v_page_id and campaign_id=p_campaign_id) then
        raise exception 'Discovery location does not belong to this campaign';
      end if;
      v_discovery_type := coalesce(nullif(v_effect->>'discovery_type',''),'other');
      if v_discovery_type not in ('location','landmark','resource','secret','faction','hazard','lore','other') then
        raise exception 'Unsupported discovery type';
      end if;
      v_visibility := coalesce(nullif(v_effect->>'visibility',''),'gm')::public.content_visibility;
      insert into public.campaign_discoveries
        (campaign_id,world_page_id,title,description,discovery_type,world_year,world_month,world_day,world_festival,visibility,discovered_by,revealed_at,created_by)
      values
        (p_campaign_id,v_page_id,v_title,coalesce(v_effect->>'description',''),v_discovery_type,
         v_session.world_year,v_session.world_month,v_session.world_day,v_session.world_festival,
         v_visibility,null,case when v_visibility in ('members','public') then now() else null end,auth.uid())
      returning id,to_jsonb(campaign_discoveries) into v_target_id,v_after;

    elsif v_kind = 'timeline_event' then
      v_title := nullif(btrim(v_effect->>'title'),'');
      if v_title is null then raise exception 'Timeline consequence requires a title'; end if;
      v_page_id := nullif(v_effect->>'world_page_id','')::uuid;
      if v_page_id is not null and not exists(select 1 from public.world_pages where id=v_page_id and campaign_id=p_campaign_id) then
        raise exception 'Timeline location does not belong to this campaign';
      end if;
      v_visibility := coalesce(nullif(v_effect->>'visibility',''),'gm')::public.content_visibility;
      insert into public.calendar_events
        (campaign_id,title,description,starts_at,event_kind,visibility,created_by,world_page_id,
         world_year,world_month,world_day,world_festival,world_time,campaign_day_number)
      values
        (p_campaign_id,v_title,coalesce(v_effect->>'description',''),
         coalesce(v_session.scheduled_at,now()),'session_consequence',v_visibility,auth.uid(),v_page_id,
         v_session.world_year,v_session.world_month,v_session.world_day,v_session.world_festival,
         v_session.world_time,v_session.campaign_day_number)
      returning id,to_jsonb(calendar_events) into v_target_id,v_after;

    else
      raise exception 'Unsupported session consequence type: %', coalesce(v_kind,'(missing)');
    end if;

    insert into public.session_outcome_effects
      (campaign_id,outcome_id,effect_kind,target_id,before_snapshot,after_snapshot,effect_data,created_by)
    values (p_campaign_id,v_outcome_id,v_kind,v_target_id,v_before,v_after,v_details,auth.uid());
  end loop;

  return v_outcome_id;
end;
$$;

revoke all on function public.apply_session_outcome_with_effects(uuid,uuid,uuid,uuid,text,text,text,jsonb) from public, anon;
grant execute on function public.apply_session_outcome_with_effects(uuid,uuid,uuid,uuid,text,text,text,jsonb) to authenticated;

comment on table public.session_outcome_effects is
  'GM-only audit snapshots of world consequences applied atomically with session outcomes.';
