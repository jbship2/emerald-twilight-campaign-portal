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
security invoker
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
