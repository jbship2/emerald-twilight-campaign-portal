-- Add indexes for foreign-key columns on the portal's largest mutable tables.
-- Existing leading-column coverage (campaign_id, character_id, parent_id) is retained.
create index if not exists campaign_items_category_id_idx
  on item_compendium.campaign_items (category_id);
create index if not exists campaign_items_created_by_idx
  on item_compendium.campaign_items (created_by);
create index if not exists campaign_items_updated_by_idx
  on item_compendium.campaign_items (updated_by);

create index if not exists item_import_staging_reviewed_by_idx
  on item_compendium.item_import_staging (reviewed_by);
create index if not exists item_import_staging_created_by_idx
  on item_compendium.item_import_staging (created_by);

create index if not exists world_pages_updated_by_idx
  on public.world_pages (updated_by);
create index if not exists world_pages_created_by_idx
  on public.world_pages (created_by);

create index if not exists characters_owner_user_id_idx
  on public.characters (owner_user_id);
create index if not exists characters_world_page_id_idx
  on public.characters (world_page_id);
create index if not exists characters_created_by_idx
  on public.characters (created_by);

create index if not exists character_sheets_updated_by_idx
  on public.character_sheets (updated_by);
