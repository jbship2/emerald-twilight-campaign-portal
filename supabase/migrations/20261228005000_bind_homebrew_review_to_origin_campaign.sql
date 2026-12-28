create or replace function app_private.guard_campaign_homebrew_review()
returns trigger language plpgsql security invoker
set search_path = pg_catalog, public, app_private
as $$
declare
  v_role text;
begin
  if tg_op = 'UPDATE' then
    if new.campaign_id is distinct from old.campaign_id then
      raise exception 'Homebrew submissions cannot be moved between campaigns' using errcode='42501';
    end if;
    v_role := app_private.current_campaign_role(old.campaign_id);
  else
    v_role := app_private.current_campaign_role(new.campaign_id);
  end if;
  if v_role is distinct from 'gm' then
    if tg_op = 'INSERT' and new.approval_status not in ('draft','pending') then
      raise exception 'Homebrew requires GM approval' using errcode='42501';
    end if;
    if tg_op = 'UPDATE' then
      if new.submitted_by is distinct from old.submitted_by then
        raise exception 'Players cannot reassign a homebrew submission' using errcode='42501';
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