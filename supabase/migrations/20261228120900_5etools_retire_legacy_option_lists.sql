-- Retire the small hand-maintained option lists now superseded by the complete pinned SRD metadata catalog.
delete from public.rules_entries
where campaign_id is null
  and category in ('spell','equipment','weapon','armor','tool')
  and source_id in (select id from public.rules_sources where source_key in ('srd-5-1','srd-5-2-1'))
  and coalesce(source_reference,'') not like '5etools v2.42.1%';
