-- Target the two unindexed self/reference foreign keys on the largest table
-- identified in the Supabase advisor snapshot (rules_entries: ~8.8k rows).
-- campaign_id is already covered by rules_entries_campaign_idx.
create index if not exists rules_entries_source_id_fk_idx
  on public.rules_entries (source_id)
  where source_id is not null;

create index if not exists rules_entries_supersedes_id_fk_idx
  on public.rules_entries (supersedes_id)
  where supersedes_id is not null;
