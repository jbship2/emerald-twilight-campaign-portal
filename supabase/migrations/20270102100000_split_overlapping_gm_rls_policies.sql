-- Security/performance: remove redundant SELECT coverage from FOR ALL policies.
-- Existing SELECT policies already authorize the same GM reads. Preserve each
-- original write predicate exactly; do not alter character creation policies.
begin;

drop policy if exists campaign_item_links_manage_gm on item_compendium.campaign_item_links;
create policy campaign_item_links_insert_gm on item_compendium.campaign_item_links
  for insert to authenticated with check (app_private.current_campaign_role(campaign_id) = 'gm');
create policy campaign_item_links_update_gm on item_compendium.campaign_item_links
  for update to authenticated using (app_private.current_campaign_role(campaign_id) = 'gm')
  with check (app_private.current_campaign_role(campaign_id) = 'gm');
create policy campaign_item_links_delete_gm on item_compendium.campaign_item_links
  for delete to authenticated using (app_private.current_campaign_role(campaign_id) = 'gm');

drop policy if exists item_categories_manage_gm on item_compendium.item_categories;
create policy item_categories_insert_gm on item_compendium.item_categories
  for insert to authenticated with check (app_private.current_campaign_role(campaign_id) = 'gm');
create policy item_categories_update_gm on item_compendium.item_categories
  for update to authenticated using (app_private.current_campaign_role(campaign_id) = 'gm')
  with check (app_private.current_campaign_role(campaign_id) = 'gm');
create policy item_categories_delete_gm on item_compendium.item_categories
  for delete to authenticated using (app_private.current_campaign_role(campaign_id) = 'gm');

drop policy if exists item_recipe_materials_manage_gm on item_compendium.item_recipe_materials;
create policy item_recipe_materials_insert_gm on item_compendium.item_recipe_materials
  for insert to authenticated with check (app_private.current_campaign_role(campaign_id) = 'gm');
create policy item_recipe_materials_update_gm on item_compendium.item_recipe_materials
  for update to authenticated using (app_private.current_campaign_role(campaign_id) = 'gm')
  with check (app_private.current_campaign_role(campaign_id) = 'gm');
create policy item_recipe_materials_delete_gm on item_compendium.item_recipe_materials
  for delete to authenticated using (app_private.current_campaign_role(campaign_id) = 'gm');

drop policy if exists item_recipe_requirements_manage_gm on item_compendium.item_recipe_requirements;
create policy item_recipe_requirements_insert_gm on item_compendium.item_recipe_requirements
  for insert to authenticated with check (app_private.current_campaign_role(campaign_id) = 'gm');
create policy item_recipe_requirements_update_gm on item_compendium.item_recipe_requirements
  for update to authenticated using (app_private.current_campaign_role(campaign_id) = 'gm')
  with check (app_private.current_campaign_role(campaign_id) = 'gm');
create policy item_recipe_requirements_delete_gm on item_compendium.item_recipe_requirements
  for delete to authenticated using (app_private.current_campaign_role(campaign_id) = 'gm');

drop policy if exists item_set_components_manage_gm on item_compendium.item_set_components;
create policy item_set_components_insert_gm on item_compendium.item_set_components
  for insert to authenticated with check (app_private.current_campaign_role(campaign_id) = 'gm');
create policy item_set_components_update_gm on item_compendium.item_set_components
  for update to authenticated using (app_private.current_campaign_role(campaign_id) = 'gm')
  with check (app_private.current_campaign_role(campaign_id) = 'gm');
create policy item_set_components_delete_gm on item_compendium.item_set_components
  for delete to authenticated using (app_private.current_campaign_role(campaign_id) = 'gm');

drop policy if exists calendar_manage_gm on public.calendar_events;
create policy calendar_insert_gm on public.calendar_events
  for insert to authenticated with check (app_private.current_campaign_role(campaign_id) = 'gm' and created_by = (select auth.uid()));
create policy calendar_update_gm on public.calendar_events
  for update to authenticated using (app_private.current_campaign_role(campaign_id) = 'gm')
  with check (app_private.current_campaign_role(campaign_id) = 'gm' and created_by = (select auth.uid()));
create policy calendar_delete_gm on public.calendar_events
  for delete to authenticated using (app_private.current_campaign_role(campaign_id) = 'gm');

drop policy if exists assets_manage_gm on public.campaign_assets;
create policy assets_insert_gm on public.campaign_assets
  for insert to authenticated with check (app_private.current_campaign_role(campaign_id) = 'gm' and created_by = (select auth.uid()));
create policy assets_update_gm on public.campaign_assets
  for update to authenticated using (app_private.current_campaign_role(campaign_id) = 'gm')
  with check (app_private.current_campaign_role(campaign_id) = 'gm' and created_by = (select auth.uid()));
create policy assets_delete_gm on public.campaign_assets
  for delete to authenticated using (app_private.current_campaign_role(campaign_id) = 'gm');

drop policy if exists maps_manage_gm on public.campaign_maps;
create policy maps_insert_gm on public.campaign_maps
  for insert to authenticated with check (app_private.current_campaign_role(campaign_id) = 'gm' and created_by = (select auth.uid()));
create policy maps_update_gm on public.campaign_maps
  for update to authenticated using (app_private.current_campaign_role(campaign_id) = 'gm')
  with check (app_private.current_campaign_role(campaign_id) = 'gm' and created_by = (select auth.uid()));
create policy maps_delete_gm on public.campaign_maps
  for delete to authenticated using (app_private.current_campaign_role(campaign_id) = 'gm');

drop policy if exists memberships_manage_gm on public.campaign_memberships;
create policy memberships_insert_gm on public.campaign_memberships
  for insert to authenticated with check (app_private.current_campaign_role(campaign_id) = 'gm');
create policy memberships_update_gm on public.campaign_memberships
  for update to authenticated using (app_private.current_campaign_role(campaign_id) = 'gm')
  with check (app_private.current_campaign_role(campaign_id) = 'gm');
create policy memberships_delete_gm on public.campaign_memberships
  for delete to authenticated using (app_private.current_campaign_role(campaign_id) = 'gm');

drop policy if exists markers_manage_gm on public.map_markers;
create policy markers_insert_gm on public.map_markers
  for insert to authenticated with check (app_private.current_campaign_role(campaign_id) = 'gm' and created_by = (select auth.uid()));
create policy markers_update_gm on public.map_markers
  for update to authenticated using (app_private.current_campaign_role(campaign_id) = 'gm')
  with check (app_private.current_campaign_role(campaign_id) = 'gm' and created_by = (select auth.uid()));
create policy markers_delete_gm on public.map_markers
  for delete to authenticated using (app_private.current_campaign_role(campaign_id) = 'gm');

drop policy if exists rules_entry_relations_write_gm on public.rules_entry_relations;
create policy rules_entry_relations_insert_gm on public.rules_entry_relations
  for insert to authenticated with check (campaign_id is not null and app_private.current_campaign_role(campaign_id) = 'gm');
create policy rules_entry_relations_update_gm on public.rules_entry_relations
  for update to authenticated using (campaign_id is not null and app_private.current_campaign_role(campaign_id) = 'gm')
  with check (campaign_id is not null and app_private.current_campaign_role(campaign_id) = 'gm');
create policy rules_entry_relations_delete_gm on public.rules_entry_relations
  for delete to authenticated using (campaign_id is not null and app_private.current_campaign_role(campaign_id) = 'gm');

drop policy if exists sessions_manage_gm on public.sessions;
create policy sessions_insert_gm on public.sessions
  for insert to authenticated with check (app_private.current_campaign_role(campaign_id) = 'gm' and created_by = (select auth.uid()));
create policy sessions_update_gm on public.sessions
  for update to authenticated using (app_private.current_campaign_role(campaign_id) = 'gm')
  with check (app_private.current_campaign_role(campaign_id) = 'gm' and created_by = (select auth.uid()));
create policy sessions_delete_gm on public.sessions
  for delete to authenticated using (app_private.current_campaign_role(campaign_id) = 'gm');

drop policy if exists event_responses_manage_self on public.event_responses;
create policy event_responses_insert_self on public.event_responses
  for insert to authenticated with check (
    user_id = (select auth.uid())
    and exists (
      select 1 from public.calendar_events e
      where e.id = event_responses.event_id
        and app_private.can_contribute_to_campaign(e.campaign_id)
    )
  );
create policy event_responses_update_self on public.event_responses
  for update to authenticated using (
    user_id = (select auth.uid())
    and exists (
      select 1 from public.calendar_events e
      where e.id = event_responses.event_id
        and app_private.can_contribute_to_campaign(e.campaign_id)
    )
  ) with check (
    user_id = (select auth.uid())
    and exists (
      select 1 from public.calendar_events e
      where e.id = event_responses.event_id
        and app_private.can_contribute_to_campaign(e.campaign_id)
    )
  );
create policy event_responses_delete_self on public.event_responses
  for delete to authenticated using (
    user_id = (select auth.uid())
    and exists (
      select 1 from public.calendar_events e
      where e.id = event_responses.event_id
        and app_private.can_contribute_to_campaign(e.campaign_id)
    )
  );

commit;
