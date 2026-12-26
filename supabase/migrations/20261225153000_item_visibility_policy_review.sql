-- Keep details linked to unrevealed items behind the same visibility boundary.
drop policy if exists item_set_components_read on item_compendium.item_set_components;
create policy item_set_components_read on item_compendium.item_set_components for select to authenticated
using (
  app_private.current_campaign_role(campaign_id)='gm'
  or (
    exists (select 1 from item_compendium.campaign_items s where s.id=set_item_id and s.campaign_id=item_set_components.campaign_id and app_private.can_view_campaign_record(s.campaign_id,s.visibility))
    and exists (select 1 from item_compendium.campaign_items c where c.id=component_item_id and c.campaign_id=item_set_components.campaign_id and app_private.can_view_campaign_record(c.campaign_id,c.visibility))
  )
);
drop policy if exists item_crafting_recipes_read on item_compendium.item_crafting_recipes;
create policy item_crafting_recipes_read on item_compendium.item_crafting_recipes for select to authenticated
using (
  app_private.current_campaign_role(campaign_id)='gm'
  or exists (select 1 from item_compendium.campaign_items i where i.id=finished_item_id and i.campaign_id=item_crafting_recipes.campaign_id and app_private.can_view_campaign_record(i.campaign_id,i.visibility))
);
drop policy if exists item_recipe_materials_read on item_compendium.item_recipe_materials;
create policy item_recipe_materials_read on item_compendium.item_recipe_materials for select to authenticated
using (
  app_private.current_campaign_role(campaign_id)='gm'
  or (
    exists (select 1 from item_compendium.item_crafting_recipes r join item_compendium.campaign_items i on i.id=r.finished_item_id
      where r.id=recipe_id and r.campaign_id=item_recipe_materials.campaign_id and app_private.can_view_campaign_record(i.campaign_id,i.visibility))
    and exists (select 1 from item_compendium.campaign_items m where m.id=material_item_id and m.campaign_id=item_recipe_materials.campaign_id and app_private.can_view_campaign_record(m.campaign_id,m.visibility))
  )
);
drop policy if exists item_recipe_requirements_read on item_compendium.item_recipe_requirements;
create policy item_recipe_requirements_read on item_compendium.item_recipe_requirements for select to authenticated
using (
  app_private.current_campaign_role(campaign_id)='gm'
  or exists (select 1 from item_compendium.item_crafting_recipes r join item_compendium.campaign_items i on i.id=r.finished_item_id
    where r.id=recipe_id and r.campaign_id=item_recipe_requirements.campaign_id and app_private.can_view_campaign_record(i.campaign_id,i.visibility))
);

-- GMs may review any staged row; only new rows must be attributed to the current GM.
drop policy if exists item_import_staging_gm_only on item_compendium.item_import_staging;
create policy item_import_staging_read_gm on item_compendium.item_import_staging for select to authenticated
using (app_private.current_campaign_role(campaign_id)='gm');
create policy item_import_staging_insert_gm on item_compendium.item_import_staging for insert to authenticated
with check (app_private.current_campaign_role(campaign_id)='gm' and created_by=(select auth.uid()));
create policy item_import_staging_update_gm on item_compendium.item_import_staging for update to authenticated
using (app_private.current_campaign_role(campaign_id)='gm')
with check (app_private.current_campaign_role(campaign_id)='gm');
create policy item_import_staging_delete_gm on item_compendium.item_import_staging for delete to authenticated
using (app_private.current_campaign_role(campaign_id)='gm');
