create or replace function public.create_player_character(
  p_campaign_id uuid,
  p_name text,
  p_ancestry text,
  p_character_class text,
  p_level integer,
  p_short_bio text,
  p_sheet_data jsonb
) returns uuid
language plpgsql
security definer
set search_path = pg_catalog, public, app_private
as $$
declare
  v_user uuid := auth.uid();
  v_character_id uuid;
begin
  if v_user is null then raise exception 'Authentication required' using errcode='28000'; end if;
  if app_private.current_campaign_role(p_campaign_id) is distinct from 'player' then
    raise exception 'Only active campaign players can create player characters' using errcode='42501';
  end if;
  if p_name is null or length(btrim(p_name)) not between 1 and 100 then
    raise exception 'Character name must be between 1 and 100 characters' using errcode='22023';
  end if;
  if p_level is null or p_level < 1 or p_level > 20 then
    raise exception 'Character level must be between 1 and 20' using errcode='22023';
  end if;
  insert into public.characters(campaign_id,owner_user_id,created_by,kind,name,ancestry,character_class,level,short_bio,visibility)
  values(p_campaign_id,v_user,v_user,'player_character',btrim(p_name),nullif(btrim(p_ancestry),''),nullif(btrim(p_character_class),''),p_level,coalesce(p_short_bio,''),'draft')
  returning id into v_character_id;
  insert into public.character_sheets(character_id,campaign_id,sheet_data,updated_by)
  values(v_character_id,p_campaign_id,coalesce(p_sheet_data,'{}'::jsonb),v_user);
  return v_character_id;
end;
$$;
revoke all on function public.create_player_character(uuid,text,text,text,integer,text,jsonb) from public, anon;
grant execute on function public.create_player_character(uuid,text,text,text,integer,text,jsonb) to authenticated;

create or replace function app_private.guard_campaign_homebrew_review()
returns trigger language plpgsql security invoker
set search_path = pg_catalog, public, app_private
as $$
begin
  if app_private.current_campaign_role(new.campaign_id) is distinct from 'gm' then
    if tg_op = 'INSERT' and new.approval_status not in ('draft','pending') then
      raise exception 'Homebrew requires GM approval' using errcode='42501';
    end if;
    if tg_op = 'UPDATE' and (
      new.approval_status is distinct from old.approval_status
      or new.gm_reviewed_by is distinct from old.gm_reviewed_by
      or new.gm_reviewed_at is distinct from old.gm_reviewed_at
      or new.gm_notes is distinct from old.gm_notes
      or new.version is distinct from old.version
    ) then
      raise exception 'Only a GM can review or version campaign homebrew' using errcode='42501';
    end if;
  else
    if tg_op = 'UPDATE' and new.approval_status in ('approved','rejected') then
      new.gm_reviewed_by := auth.uid();
      new.gm_reviewed_at := coalesce(new.gm_reviewed_at,now());
    end if;
  end if;
  new.updated_at := now();
  return new;
end;
$$;
drop trigger if exists guard_campaign_homebrew_review on public.campaign_homebrew;
create trigger guard_campaign_homebrew_review before insert or update on public.campaign_homebrew
for each row execute function app_private.guard_campaign_homebrew_review();
