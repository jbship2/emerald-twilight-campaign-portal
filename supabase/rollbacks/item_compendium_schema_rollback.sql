-- Rollback for the additive item_compendium schema.
-- Remove item_compendium from Supabase Data API > Exposed schemas before running.
-- This drops all item-compendium rows. Only use before importing campaign items.
begin;
drop schema if exists item_compendium cascade;
drop function if exists app_private.seed_new_campaign_item_categories();
drop function if exists app_private.seed_campaign_item_categories(uuid);
drop function if exists app_private.enforce_campaign_item_relationships();
commit;
