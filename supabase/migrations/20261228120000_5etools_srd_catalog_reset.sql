-- Pin and refresh the global open-SRD catalog from 5etools v2.42.1 metadata only.
create unique index if not exists rules_entries_global_catalog_key on public.rules_entries (ruleset_version,category,slug) where campaign_id is null;
delete from public.rules_entries where campaign_id is null and source_id in (select id from public.rules_sources where source_key in ('srd-5-1','srd-5-2-1'));
