create or replace function app_private.guard_player_character_owner_update()
returns trigger language plpgsql security invoker
set search_path = pg_catalog, public, app_private
as $$
begin
  if app_private.current_campaign_role(old.campaign_id) is distinct from 'gm' and old.owner_user_id = auth.uid() then
    if old.kind <> 'player_character' then raise exception 'Players may only edit their own player characters' using errcode='42501'; end if;
    if new.owner_user_id is distinct from old.owner_user_id
       or new.kind is distinct from old.kind
       or new.created_by is distinct from old.created_by
       or new.campaign_id is distinct from old.campaign_id then
      raise exception 'Players cannot transfer ownership, change character type/provenance, or move characters between campaigns' using errcode='42501';
    end if;
  end if;
  return new;
end;
$$;
create or replace function app_private.guard_campaign_homebrew_review()
returns trigger language plpgsql security invoker
set search_path = pg_catalog, public, app_private
as $$
begin
  if app_private.current_campaign_role(new.campaign_id) is distinct from 'gm' then
    if tg_op = 'INSERT' and new.approval_status not in ('draft','pending') then
      raise exception 'Homebrew requires GM approval' using errcode='42501';
    end if;
    if tg_op = 'UPDATE' then
      if new.campaign_id is distinct from old.campaign_id or new.submitted_by is distinct from old.submitted_by then
        raise exception 'Players cannot move or reassign a homebrew submission' using errcode='42501';
      end if;
      if new.approval_status is distinct from old.approval_status
        or new.gm_reviewed_by is distinct from old.gm_reviewed_by
        or new.gm_reviewed_at is distinct from old.gm_reviewed_at
        or new.gm_notes is distinct from old.gm_notes
        or new.version is distinct from old.version then
        raise exception 'Only a GM can review or version campaign homebrew' using errcode='42501';
      end if;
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