-- Phase 8: session preparation, journal, wiki links, and quest outcomes.
create unique index if not exists sessions_id_campaign_uidx on public.sessions (id, campaign_id);
create unique index if not exists world_pages_id_campaign_uidx on public.world_pages (id, campaign_id);
create unique index if not exists campaign_quests_id_campaign_uidx on public.campaign_quests (id, campaign_id);
create unique index if not exists quest_objectives_id_quest_campaign_uidx on public.quest_objectives (id, quest_id, campaign_id);

create table public.session_preparations (
  id uuid primary key default gen_random_uuid(),
  campaign_id uuid not null references public.campaigns(id) on delete cascade,
  session_id uuid not null,
  strong_start text not null default '',
  scenes text[] not null default '{}',
  secrets_and_clues text[] not null default '{}',
  fantastic_locations text[] not null default '{}',
  npcs text[] not null default '{}',
  monsters text[] not null default '{}',
  treasure text[] not null default '{}',
  scratchpad text not null default '',
  updated_by uuid references auth.users(id),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint session_preparations_one_per_session unique (session_id),
  constraint session_preparations_session_campaign_fk
    foreign key (session_id, campaign_id) references public.sessions(id, campaign_id) on delete cascade
);

create table public.session_gm_notes (
  campaign_id uuid not null references public.campaigns(id) on delete cascade,
  session_id uuid not null,
  prep_notes text not null default '',
  gm_notes text not null default '',
  updated_by uuid references auth.users(id),
  updated_at timestamptz not null default now(),
  primary key (session_id),
  constraint session_gm_notes_session_campaign_fk
    foreign key (session_id, campaign_id) references public.sessions(id, campaign_id) on delete cascade
);

create table public.session_journals (
  campaign_id uuid not null references public.campaigns(id) on delete cascade,
  session_id uuid not null,
  player_summary text not null default '',
  updated_by uuid references auth.users(id),
  updated_at timestamptz not null default now(),
  primary key (session_id),
  constraint session_journals_session_campaign_fk
    foreign key (session_id, campaign_id) references public.sessions(id, campaign_id) on delete cascade
);

create table public.session_preparation_links (
  id uuid primary key default gen_random_uuid(),
  campaign_id uuid not null references public.campaigns(id) on delete cascade,
  session_id uuid not null,
  world_page_id uuid not null,
  link_kind text not null default 'reference'
    check (link_kind in ('location','npc','faction','reference')),
  created_by uuid not null references auth.users(id),
  created_at timestamptz not null default now(),
  constraint session_preparation_links_unique unique (session_id, world_page_id, link_kind),
  constraint session_preparation_links_session_campaign_fk
    foreign key (session_id, campaign_id) references public.sessions(id, campaign_id) on delete cascade,
  constraint session_preparation_links_page_campaign_fk
    foreign key (world_page_id, campaign_id) references public.world_pages(id, campaign_id) on delete cascade
);

create table public.session_outcomes (
  id uuid primary key default gen_random_uuid(),
  campaign_id uuid not null references public.campaigns(id) on delete cascade,
  session_id uuid not null,
  quest_id uuid not null,
  objective_id uuid,
  outcome_text text not null,
  quest_status_after text check (quest_status_after is null or quest_status_after in ('not_started','active','blocked','completed','failed','on_hold')),
  objective_status_after text check (objective_status_after is null or objective_status_after in ('pending','in_progress','completed','failed','skipped')),
  created_by uuid not null references auth.users(id),
  created_at timestamptz not null default now(),
  constraint session_outcomes_session_campaign_fk
    foreign key (session_id, campaign_id) references public.sessions(id, campaign_id) on delete cascade,
  constraint session_outcomes_quest_campaign_fk
    foreign key (quest_id, campaign_id) references public.campaign_quests(id, campaign_id) on delete cascade,
  constraint session_outcomes_objective_quest_campaign_fk
    foreign key (objective_id, quest_id, campaign_id) references public.quest_objectives(id, quest_id, campaign_id) on delete cascade
);

create index session_preparations_campaign_idx on public.session_preparations(campaign_id);
create index session_preparation_links_session_idx on public.session_preparation_links(campaign_id, session_id);
create index session_outcomes_session_idx on public.session_outcomes(campaign_id, session_id, created_at desc);

alter table public.session_preparations enable row level security;
alter table public.session_gm_notes enable row level security;
alter table public.session_journals enable row level security;
alter table public.session_preparation_links enable row level security;
alter table public.session_outcomes enable row level security;

grant select, insert, update, delete on public.session_preparations to authenticated;
grant select, insert, update, delete on public.session_gm_notes to authenticated;
grant select, insert, update, delete on public.session_journals to authenticated;
grant select, insert, update, delete on public.session_preparation_links to authenticated;
grant select, insert, update, delete on public.session_outcomes to authenticated;

create policy session_preparations_read_gm on public.session_preparations
  for select to authenticated using (app_private.current_campaign_role(campaign_id) = 'gm');
create policy session_preparations_insert_gm on public.session_preparations
  for insert to authenticated with check (
    app_private.current_campaign_role(campaign_id) = 'gm'
    and updated_by = (select auth.uid())
  );
create policy session_preparations_update_gm on public.session_preparations
  for update to authenticated using (app_private.current_campaign_role(campaign_id) = 'gm')
  with check (app_private.current_campaign_role(campaign_id) = 'gm' and updated_by = (select auth.uid()));
create policy session_preparations_delete_gm on public.session_preparations
  for delete to authenticated using (app_private.current_campaign_role(campaign_id) = 'gm');

create policy session_gm_notes_read_gm on public.session_gm_notes
  for select to authenticated using (app_private.current_campaign_role(campaign_id) = 'gm');
create policy session_gm_notes_insert_gm on public.session_gm_notes
  for insert to authenticated with check (
    app_private.current_campaign_role(campaign_id) = 'gm'
    and updated_by = (select auth.uid())
  );
create policy session_gm_notes_update_gm on public.session_gm_notes
  for update to authenticated using (app_private.current_campaign_role(campaign_id) = 'gm')
  with check (app_private.current_campaign_role(campaign_id) = 'gm' and updated_by = (select auth.uid()));
create policy session_gm_notes_delete_gm on public.session_gm_notes
  for delete to authenticated using (app_private.current_campaign_role(campaign_id) = 'gm');

create policy session_journals_read_by_session_visibility on public.session_journals
  for select to authenticated using (
    exists (
      select 1 from public.sessions s
      where s.id = session_journals.session_id
        and s.campaign_id = session_journals.campaign_id
        and app_private.can_view_campaign_record(s.campaign_id, s.visibility)
    )
  );
create policy session_journals_insert_gm on public.session_journals
  for insert to authenticated with check (
    app_private.current_campaign_role(campaign_id) = 'gm'
    and updated_by = (select auth.uid())
  );
create policy session_journals_update_gm on public.session_journals
  for update to authenticated using (app_private.current_campaign_role(campaign_id) = 'gm')
  with check (app_private.current_campaign_role(campaign_id) = 'gm' and updated_by = (select auth.uid()));
create policy session_journals_delete_gm on public.session_journals
  for delete to authenticated using (app_private.current_campaign_role(campaign_id) = 'gm');

create policy session_preparation_links_read_gm on public.session_preparation_links
  for select to authenticated using (app_private.current_campaign_role(campaign_id) = 'gm');
create policy session_preparation_links_insert_gm on public.session_preparation_links
  for insert to authenticated with check (
    app_private.current_campaign_role(campaign_id) = 'gm'
    and created_by = (select auth.uid())
  );
create policy session_preparation_links_delete_gm on public.session_preparation_links
  for delete to authenticated using (app_private.current_campaign_role(campaign_id) = 'gm');

create policy session_outcomes_read_gm on public.session_outcomes
  for select to authenticated using (app_private.current_campaign_role(campaign_id) = 'gm');
create policy session_outcomes_insert_gm on public.session_outcomes
  for insert to authenticated with check (
    app_private.current_campaign_role(campaign_id) = 'gm'
    and created_by = (select auth.uid())
  );
create policy session_outcomes_delete_gm on public.session_outcomes
  for delete to authenticated using (app_private.current_campaign_role(campaign_id) = 'gm');

create or replace function public.apply_session_outcome(
  p_campaign_id uuid,
  p_session_id uuid,
  p_quest_id uuid,
  p_objective_id uuid,
  p_outcome_text text,
  p_quest_status text default null,
  p_objective_status text default null
) returns uuid
language plpgsql
security invoker
set search_path = public, pg_temp
as $$
declare
  v_outcome_id uuid;
begin
  if app_private.current_campaign_role(p_campaign_id) is distinct from 'gm' then
    raise exception 'GM access is required to record session outcomes';
  end if;
  if not exists (select 1 from public.sessions where id = p_session_id and campaign_id = p_campaign_id) then
    raise exception 'Session does not belong to this campaign';
  end if;
  if not exists (select 1 from public.campaign_quests where id = p_quest_id and campaign_id = p_campaign_id) then
    raise exception 'Quest does not belong to this campaign';
  end if;
  if p_objective_id is not null and not exists (
    select 1 from public.quest_objectives
    where id = p_objective_id and quest_id = p_quest_id and campaign_id = p_campaign_id
  ) then
    raise exception 'Objective does not belong to the selected quest';
  end if;
  if p_quest_status is not null then
    update public.campaign_quests
      set status = p_quest_status, updated_at = now()
      where id = p_quest_id and campaign_id = p_campaign_id;
  end if;
  if p_objective_status is not null then
    if p_objective_id is null then
      raise exception 'Select an objective before setting its status';
    end if;
    update public.quest_objectives
      set status = p_objective_status, updated_at = now()
      where id = p_objective_id and quest_id = p_quest_id and campaign_id = p_campaign_id;
  end if;
  insert into public.session_outcomes (
    campaign_id, session_id, quest_id, objective_id, outcome_text,
    quest_status_after, objective_status_after, created_by
  ) values (
    p_campaign_id, p_session_id, p_quest_id, p_objective_id, nullif(btrim(p_outcome_text), ''),
    p_quest_status, p_objective_status, auth.uid()
  ) returning id into v_outcome_id;
  return v_outcome_id;
end;
$$;

grant execute on function public.apply_session_outcome(uuid,uuid,uuid,uuid,text,text,text) to authenticated;
comment on table public.session_preparations is 'GM-only session preparation following the campaign session prep template.';
comment on table public.session_gm_notes is 'GM-only session notes and private preparation notes.';
comment on table public.session_journals is 'Player-facing session summaries, readable only when the parent session is visible.';
comment on table public.session_preparation_links is 'GM-only links from session preparation to canonical campaign wiki records.';
comment on table public.session_outcomes is 'GM-only session outcomes with transactional quest and objective progression updates.';
