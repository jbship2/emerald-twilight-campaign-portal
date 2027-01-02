-- Phase 12.1: preserve an immutable history of regional condition changes.
-- Existing conditions receive one baseline snapshot; earlier edits cannot be reconstructed.
create table public.campaign_regional_state_history (
  id uuid primary key default gen_random_uuid(),
  campaign_id uuid not null references public.campaigns(id) on delete cascade,
  state_id uuid not null,
  action text not null check (action in ('baseline','created','updated','deleted')),
  snapshot jsonb not null,
  changed_fields text[] not null default '{}',
  changed_by uuid references auth.users(id) on delete set null,
  recorded_at timestamptz not null default now()
);

create index campaign_regional_state_history_lookup_idx
  on public.campaign_regional_state_history (campaign_id, state_id, recorded_at desc);

alter table public.campaign_regional_state_history enable row level security;
grant select on public.campaign_regional_state_history to authenticated;
revoke insert, update, delete, truncate, references, trigger
  on public.campaign_regional_state_history from anon, authenticated;

create policy regional_state_history_read_gm
  on public.campaign_regional_state_history
  for select to authenticated
  using (app_private.current_campaign_role(campaign_id) = 'gm');

-- Seed a baseline snapshot for each condition that already exists. This is not
-- represented as reconstructed history: it marks the state at migration time.
insert into public.campaign_regional_state_history
  (campaign_id, state_id, action, snapshot, changed_fields, changed_by, recorded_at)
select campaign_id, id, 'baseline', to_jsonb(s), '{}'::text[],
       coalesce(updated_by, created_by), coalesce(updated_at, created_at, now())
from public.campaign_regional_states s;

create or replace function public.capture_regional_state_history()
returns trigger
language plpgsql
security definer
set search_path = pg_catalog, public
as $$
declare
  v_changed_fields text[];
begin
  if tg_op = 'DELETE' then
    insert into public.campaign_regional_state_history
      (campaign_id, state_id, action, snapshot, changed_fields, changed_by)
    values (old.campaign_id, old.id, 'deleted', to_jsonb(old),
            array['deleted']::text[], auth.uid());
    return old;
  elsif tg_op = 'INSERT' then
    insert into public.campaign_regional_state_history
      (campaign_id, state_id, action, snapshot, changed_fields, changed_by)
    values (new.campaign_id, new.id, 'created', to_jsonb(new),
            array[]::text[], coalesce(auth.uid(), new.created_by));
    return new;
  end if;

  select coalesce(array_agg(k.key order by k.key), '{}'::text[])
    into v_changed_fields
  from jsonb_object_keys(to_jsonb(new)) as k(key)
  where (to_jsonb(old) -> k.key) is distinct from (to_jsonb(new) -> k.key);

  if cardinality(v_changed_fields) > 0 then
    insert into public.campaign_regional_state_history
      (campaign_id, state_id, action, snapshot, changed_fields, changed_by)
    values (new.campaign_id, new.id, 'updated', to_jsonb(new),
            v_changed_fields, coalesce(auth.uid(), new.updated_by));
  end if;
  return new;
end;
$$;

revoke all on function public.capture_regional_state_history() from public, anon, authenticated;

create trigger campaign_regional_state_history_capture
  after insert or update or delete on public.campaign_regional_states
  for each row execute function public.capture_regional_state_history();

comment on table public.campaign_regional_state_history is
  'Immutable GM-only snapshots of regional condition creation, edits, and deletion. Existing rows begin with a baseline snapshot.';
