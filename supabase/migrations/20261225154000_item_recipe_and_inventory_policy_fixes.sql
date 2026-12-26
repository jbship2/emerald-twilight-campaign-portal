-- Preserve GM administration across multiple GMs and let a character owner remove their own inventory row.
drop policy if exists item_crafting_recipes_manage_gm on item_compendium.item_crafting_recipes;
create policy item_crafting_recipes_insert_gm on item_compendium.item_crafting_recipes for insert to authenticated
with check (app_private.current_campaign_role(campaign_id)='gm' and created_by=(select auth.uid()));
create policy item_crafting_recipes_update_gm on item_compendium.item_crafting_recipes for update to authenticated
using (app_private.current_campaign_role(campaign_id)='gm')
with check (app_private.current_campaign_role(campaign_id)='gm');
create policy item_crafting_recipes_delete_gm on item_compendium.item_crafting_recipes for delete to authenticated
using (app_private.current_campaign_role(campaign_id)='gm');

drop policy if exists campaign_item_inventory_delete_gm on item_compendium.campaign_item_inventory;
create policy campaign_item_inventory_delete_owner_or_gm on item_compendium.campaign_item_inventory for delete to authenticated
using (
  app_private.current_campaign_role(campaign_id)='gm'
  or (holder_kind='character' and exists (
    select 1 from public.characters c where c.id=character_id
      and c.campaign_id=campaign_item_inventory.campaign_id
      and c.owner_user_id=(select auth.uid())
  ))
);
