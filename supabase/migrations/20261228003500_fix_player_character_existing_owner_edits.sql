create or replace function app_private.guard_player_character_owner_update()
returns trigger language plpgsql security invoker set search_path = pg_catalog, public, app_private
as $$
begin
  if app_private.current_campaign_role(old.campaign_id) is distinct from 'gm' then
    if old.owner_user_id = auth.uid() then
      if old.kind <> 'player_character' then raise exception 'Players may only edit their own player characters' using errcode = '42501'; end if;
      if new.owner_user_id is distinct from old.owner_user_id or new.kind is distinct from old.kind or new.created_by is distinct from old.created_by then
        raise exception 'Players cannot transfer character ownership or change character type/provenance' using errcode = '42501';
      end if;
    end if;
  end if;
  return new;
end;
$$;
drop trigger if exists guard_player_character_owner_update on public.characters;
create trigger guard_player_character_owner_update before update on public.characters for each row execute function app_private.guard_player_character_owner_update();
drop policy if exists characters_edit_gm_or_owner on public.characters;
create policy characters_edit_gm_or_owner on public.characters for update to authenticated
using (app_private.current_campaign_role(campaign_id) = 'gm' or (owner_user_id = (select auth.uid()) and app_private.can_contribute_to_campaign(campaign_id)))
with check (app_private.current_campaign_role(campaign_id) = 'gm' or (
owner_user_id = (select auth.uid()) and kind = 'player_character'
and visibility in ('draft'::public.content_visibility,'members'::public.content_visibility)
and app_private.can_contribute_to_campaign(campaign_id)));
