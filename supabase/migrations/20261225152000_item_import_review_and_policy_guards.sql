-- Keep normalized import provenance and unresolved rows for GM review.
alter table item_compendium.campaign_items
  add column if not exists source_metadata jsonb not null default '{}'::jsonb,
  add column if not exists review_status text not null default 'approved'
    check (review_status in ('approved','needs_review','conflict','unverified'));
create index if not exists campaign_items_review_idx on item_compendium.campaign_items(campaign_id, review_status) where review_status <> 'approved';
create index if not exists campaign_items_source_idx on item_compendium.campaign_items using gin(source_metadata);

create table if not exists item_compendium.item_import_staging (
  id uuid primary key default gen_random_uuid(),
  campaign_id uuid not null references public.campaigns(id) on delete cascade,
  source_name text not null default 'JSON import',
  source_sheet text,
  source_row text,
  duplicate_key text,
  issue text not null check (issue in ('duplicate','incomplete','conflict','unmapped_category','invalid_record')),
  raw_record jsonb not null check (jsonb_typeof(raw_record)='object'),
  proposed_record jsonb not null default '{}'::jsonb check (jsonb_typeof(proposed_record)='object'),
  reviewed boolean not null default false,
  reviewed_by uuid references auth.users(id) on delete set null,
  reviewed_at timestamptz,
  created_by uuid not null references auth.users(id) on delete restrict,
  created_at timestamptz not null default now()
);
create index if not exists item_import_staging_campaign_idx on item_compendium.item_import_staging(campaign_id,reviewed,created_at desc);
create index if not exists item_import_staging_duplicate_idx on item_compendium.item_import_staging(campaign_id,duplicate_key) where duplicate_key is not null;
alter table item_compendium.item_import_staging enable row level security;
create policy item_import_staging_gm_only on item_compendium.item_import_staging for all to authenticated
using (app_private.current_campaign_role(campaign_id)='gm')
with check (app_private.current_campaign_role(campaign_id)='gm' and created_by=(select auth.uid()));
grant select,insert,update,delete on item_compendium.item_import_staging to authenticated;

-- Enforce campaign consistency for category assignment and protect item visibility
-- when players add a found item to their character inventory.
create or replace function app_private.enforce_campaign_item_relationships()
returns trigger language plpgsql set search_path=''
as $$
declare item_campaign uuid; related_campaign uuid;
begin
  if tg_table_name='item_categories' then
    if new.parent_id is not null then
      select campaign_id into related_campaign from item_compendium.item_categories where id=new.parent_id;
      if related_campaign is distinct from new.campaign_id then raise exception 'Category parent must belong to the same campaign'; end if;
    end if;
  elsif tg_table_name='campaign_items' then
    if new.category_id is not null then
      select campaign_id into related_campaign from item_compendium.item_categories where id=new.category_id;
      if related_campaign is distinct from new.campaign_id then raise exception 'Item category must belong to the same campaign'; end if;
    end if;
  elsif tg_table_name='item_set_components' then
    select campaign_id into item_campaign from item_compendium.campaign_items where id=new.set_item_id;
    select campaign_id into related_campaign from item_compendium.campaign_items where id=new.component_item_id;
    if item_campaign is distinct from new.campaign_id or related_campaign is distinct from new.campaign_id then raise exception 'Set items must belong to the same campaign'; end if;
  elsif tg_table_name='item_crafting_recipes' then
    select campaign_id into item_campaign from item_compendium.campaign_items where id=new.finished_item_id;
    if item_campaign is distinct from new.campaign_id then raise exception 'Recipe item must belong to the same campaign'; end if;
  elsif tg_table_name='item_recipe_materials' then
    select campaign_id into item_campaign from item_compendium.item_crafting_recipes where id=new.recipe_id;
    select campaign_id into related_campaign from item_compendium.campaign_items where id=new.material_item_id;
    if item_campaign is distinct from new.campaign_id or related_campaign is distinct from new.campaign_id then raise exception 'Recipe references must belong to the same campaign'; end if;
  elsif tg_table_name='item_recipe_requirements' then
    select campaign_id into item_campaign from item_compendium.item_crafting_recipes where id=new.recipe_id;
    if item_campaign is distinct from new.campaign_id then raise exception 'Recipe requirements must belong to the same campaign'; end if;
  elsif tg_table_name='campaign_item_inventory' then
    select campaign_id into item_campaign from item_compendium.campaign_items where id=new.item_id;
    if item_campaign is distinct from new.campaign_id then raise exception 'Inventory item must belong to the same campaign'; end if;
    if new.character_id is not null then
      select campaign_id into related_campaign from public.characters where id=new.character_id;
      if related_campaign is distinct from new.campaign_id then raise exception 'Inventory character must belong to the same campaign'; end if;
    end if;
    if new.holder_page_id is not null then
      select campaign_id into related_campaign from public.world_pages where id=new.holder_page_id;
      if related_campaign is distinct from new.campaign_id then raise exception 'Inventory holder must belong to the same campaign'; end if;
    end if;
  elsif tg_table_name='campaign_item_links' then
    select campaign_id into item_campaign from item_compendium.campaign_items where id=new.item_id;
    select campaign_id into related_campaign from public.world_pages where id=new.world_page_id;
    if item_campaign is distinct from new.campaign_id or related_campaign is distinct from new.campaign_id then raise exception 'Item links must remain within one campaign'; end if;
  end if;
  return new;
end $$;
create trigger campaign_items_campaign_guard before insert or update on item_compendium.campaign_items for each row execute function app_private.enforce_campaign_item_relationships();

drop policy if exists campaign_item_inventory_insert on item_compendium.campaign_item_inventory;
create policy campaign_item_inventory_insert on item_compendium.campaign_item_inventory for insert to authenticated
with check (
  created_by=(select auth.uid())
  and exists (select 1 from item_compendium.campaign_items i where i.id=item_id and i.campaign_id=campaign_item_inventory.campaign_id and app_private.can_view_campaign_record(i.campaign_id,i.visibility))
  and (
    app_private.current_campaign_role(campaign_id)='gm'
    or (holder_kind='character' and exists (select 1 from public.characters c where c.id=character_id and c.owner_user_id=(select auth.uid()) and c.campaign_id=campaign_item_inventory.campaign_id))
  )
);
drop policy if exists campaign_item_inventory_update on item_compendium.campaign_item_inventory;
create policy campaign_item_inventory_update on item_compendium.campaign_item_inventory for update to authenticated
using (
  app_private.current_campaign_role(campaign_id)='gm'
  or (holder_kind='character' and exists (select 1 from public.characters c where c.id=character_id and c.owner_user_id=(select auth.uid()) and c.campaign_id=campaign_item_inventory.campaign_id))
)
with check (
  exists (select 1 from item_compendium.campaign_items i where i.id=item_id and i.campaign_id=campaign_item_inventory.campaign_id and app_private.can_view_campaign_record(i.campaign_id,i.visibility))
  and (
    app_private.current_campaign_role(campaign_id)='gm'
    or (holder_kind='character' and exists (select 1 from public.characters c where c.id=character_id and c.owner_user_id=(select auth.uid()) and c.campaign_id=campaign_item_inventory.campaign_id))
  )
);
