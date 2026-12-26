-- Avoid resolving fields on trigger records from other item tables.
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
