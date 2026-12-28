-- Modular, edition-aware rules catalog for the Emerald Twilight campaign portal.
-- 5e.tools is recorded as a reference-only source; imported open content must come from SRD 5.1 / 5.2.1 with CC-BY-4.0 attribution.

create table if not exists public.rules_sources (
 id uuid primary key default gen_random_uuid(), source_key text not null unique,
 source_name text not null, source_kind text not null check(source_kind in ('official_srd','reference_site','campaign_homebrew','other')),
 ruleset_version text not null check(ruleset_version in ('2014','2024','both')), version_label text not null default '',
 license_code text, attribution_text text, source_url text not null, notes text not null default '',
 is_reference_only boolean not null default false, created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);
insert into public.rules_sources(source_key,source_name,source_kind,ruleset_version,version_label,license_code,attribution_text,source_url,notes,is_reference_only) values
('srd-5-1','System Reference Document 5.1','official_srd','2014','SRD 5.1','CC-BY-4.0','This work includes material from the System Reference Document 5.1 (SRD 5.1) by Wizards of the Coast LLC, available at https://www.dndbeyond.com/srd. The SRD 5.1 is licensed under the Creative Commons Attribution 4.0 International License, available at https://creativecommons.org/licenses/by/4.0/legalcode.','https://www.dndbeyond.com/srd','Open rules content for the 2014 rules baseline. Preserve attribution.',false),
('srd-5-2-1','System Reference Document 5.2.1','official_srd','2024','SRD 5.2.1','CC-BY-4.0','This work includes material from the System Reference Document 5.2.1 (SRD 5.2.1) by Wizards of the Coast LLC, available at https://www.dndbeyond.com/srd. The SRD 5.2.1 is licensed under the Creative Commons Attribution 4.0 International License, available at https://creativecommons.org/licenses/by/4.0/legalcode.','https://www.dndbeyond.com/srd','Open rules content for the 2024 rules baseline. Preserve attribution.',false),
('5e-tools-reference','5e.tools','reference_site','both','Continuously updated reference',null,null,'https://5e.tools/','Research and cross-check only; do not ingest or redistribute book-derived datasets.',true)
on conflict(source_key) do update set source_name=excluded.source_name,source_kind=excluded.source_kind,ruleset_version=excluded.ruleset_version,version_label=excluded.version_label,license_code=excluded.license_code,attribution_text=excluded.attribution_text,source_url=excluded.source_url,notes=excluded.notes,is_reference_only=excluded.is_reference_only,updated_at=now();

create table if not exists public.rules_entries (
 id uuid primary key default gen_random_uuid(), campaign_id uuid references public.campaigns(id) on delete cascade,
 source_id uuid references public.rules_sources(id) on delete restrict, supersedes_id uuid references public.rules_entries(id) on delete set null,
 ruleset_version text not null check(ruleset_version in ('2014','2024','both')),
 category text not null check(category in ('rule','condition','species','background','class','subclass','feat','spell','equipment','weapon','armor','tool','language','creature','hazard','vehicle','optional_rule','other')),
 slug text not null, name text not null, short_summary text not null default '', rules_text text not null default '',
 mechanics jsonb not null default '{}'::jsonb, prerequisites jsonb not null default '{}'::jsonb, tags text[] not null default '{}',
 source_reference text not null default '', source_url text not null default '', content_license text, attribution_text text,
 publication_status text not null default 'draft' check(publication_status in ('draft','published','archived')),
 version integer not null default 1 check(version>0), created_by uuid default auth.uid(), updated_by uuid default auth.uid(),
 created_at timestamptz not null default now(), updated_at timestamptz not null default now(), search_vector tsvector not null default ''::tsvector,
 constraint rules_entries_global_license_check check(campaign_id is not null or (content_license='CC-BY-4.0' and source_id is not null))
);
create unique index if not exists rules_entries_scope_slug_uq on public.rules_entries(coalesce(campaign_id,'00000000-0000-0000-0000-000000000000'::uuid),ruleset_version,category,slug);
create index if not exists rules_entries_search_idx on public.rules_entries using gin(search_vector);
create index if not exists rules_entries_category_idx on public.rules_entries(category,ruleset_version,publication_status);
create index if not exists rules_entries_campaign_idx on public.rules_entries(campaign_id,publication_status);

create table if not exists public.rules_entry_relations (
 id uuid primary key default gen_random_uuid(), campaign_id uuid references public.campaigns(id) on delete cascade,
 from_entry_id uuid not null references public.rules_entries(id) on delete cascade,
 to_entry_id uuid not null references public.rules_entries(id) on delete cascade,
 relation_type text not null check(relation_type in ('prerequisite','grants','references','variant_of','replaces','synergy','related')),
 notes text not null default '', created_by uuid default auth.uid(), created_at timestamptz not null default now(),
 constraint rules_entry_relations_no_self check(from_entry_id<>to_entry_id),
 constraint rules_entry_relations_unique unique(from_entry_id,to_entry_id,relation_type)
);
alter table public.rules_sources enable row level security;
alter table public.rules_entries enable row level security;
alter table public.rules_entry_relations enable row level security;
drop policy if exists rules_sources_read_authenticated on public.rules_sources;
create policy rules_sources_read_authenticated on public.rules_sources for select to authenticated using(true);
drop policy if exists rules_entries_read on public.rules_entries;
create policy rules_entries_read on public.rules_entries for select to authenticated using(
 (campaign_id is null and publication_status='published' and content_license='CC-BY-4.0')
 or (campaign_id is not null and (app_private.current_campaign_role(campaign_id)='gm' or (publication_status='published' and app_private.can_view_campaign_record(campaign_id,'members'::content_visibility)))
));
drop policy if exists rules_entries_insert_gm on public.rules_entries;
create policy rules_entries_insert_gm on public.rules_entries for insert to authenticated with check(campaign_id is not null and app_private.current_campaign_role(campaign_id)='gm' and created_by=(select auth.uid()));
drop policy if exists rules_entries_update_gm on public.rules_entries;
create policy rules_entries_update_gm on public.rules_entries for update to authenticated using(campaign_id is not null and app_private.current_campaign_role(campaign_id)='gm') with check(campaign_id is not null and app_private.current_campaign_role(campaign_id)='gm');
drop policy if exists rules_entries_delete_gm on public.rules_entries;
create policy rules_entries_delete_gm on public.rules_entries for delete to authenticated using(campaign_id is not null and app_private.current_campaign_role(campaign_id)='gm');
drop policy if exists rules_entry_relations_read on public.rules_entry_relations;
create policy rules_entry_relations_read on public.rules_entry_relations for select to authenticated using(
 (campaign_id is null and exists(select 1 from public.rules_entries a join public.rules_entries b on b.id=to_entry_id where a.id=from_entry_id and a.publication_status='published' and b.publication_status='published'))
 or (campaign_id is not null and (app_private.current_campaign_role(campaign_id)='gm' or app_private.can_view_campaign_record(campaign_id,'members'::content_visibility)))
);
drop policy if exists rules_entry_relations_write_gm on public.rules_entry_relations;
create policy rules_entry_relations_write_gm on public.rules_entry_relations for all to authenticated using(campaign_id is not null and app_private.current_campaign_role(campaign_id)='gm') with check(campaign_id is not null and app_private.current_campaign_role(campaign_id)='gm');
grant select on public.rules_sources to authenticated;
grant select,insert,update,delete on public.rules_entries to authenticated;
grant select,insert,update,delete on public.rules_entry_relations to authenticated;
create or replace function app_private.touch_rules_entry_updated_at() returns trigger language plpgsql set search_path=public,pg_temp as $$
begin new.updated_at=now(); new.updated_by=auth.uid(); new.search_vector=to_tsvector('english'::regconfig,coalesce(new.name,'')||' '||coalesce(new.short_summary,'')||' '||coalesce(new.rules_text,'')||' '||array_to_string(new.tags,' ')); return new; end; $$;
create or replace function app_private.touch_rules_source_updated_at() returns trigger language plpgsql set search_path=public,pg_temp as $$
begin new.updated_at=now(); return new; end; $$;
create or replace function app_private.index_rules_entry_insert() returns trigger language plpgsql set search_path=public,pg_temp as $$
begin new.search_vector=to_tsvector('english'::regconfig,coalesce(new.name,'')||' '||coalesce(new.short_summary,'')||' '||coalesce(new.rules_text,'')||' '||array_to_string(new.tags,' ')); return new; end; $$;
drop trigger if exists rules_entries_touch_updated_at on public.rules_entries;
create trigger rules_entries_touch_updated_at before update on public.rules_entries for each row execute function app_private.touch_rules_entry_updated_at();
drop trigger if exists rules_entries_index_insert on public.rules_entries;
create trigger rules_entries_index_insert before insert on public.rules_entries for each row execute function app_private.index_rules_entry_insert();
drop trigger if exists rules_sources_touch_updated_at on public.rules_sources;
create trigger rules_sources_touch_updated_at before update on public.rules_sources for each row execute function app_private.touch_rules_source_updated_at();
