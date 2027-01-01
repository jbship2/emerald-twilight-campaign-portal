-- Keep the constraint-backed unique index and remove the redundant duplicate.
-- campaign_quests_id_campaign_id_key remains the enforcing unique index.
drop index if exists public.campaign_quests_id_campaign_uidx;
