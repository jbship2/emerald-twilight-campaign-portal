drop policy if exists campaign_quests_manage_gm on public.campaign_quests;
create policy campaign_quests_insert_gm on public.campaign_quests
 for insert to authenticated with check (app_private.current_campaign_role(campaign_id)='gm' and created_by=(select auth.uid()));
create policy campaign_quests_update_gm on public.campaign_quests
 for update to authenticated using (app_private.current_campaign_role(campaign_id)='gm')
 with check (app_private.current_campaign_role(campaign_id)='gm' and created_by=(select auth.uid()));
create policy campaign_quests_delete_gm on public.campaign_quests
 for delete to authenticated using (app_private.current_campaign_role(campaign_id)='gm');

drop policy if exists quest_objectives_manage_gm on public.quest_objectives;
create policy quest_objectives_insert_gm on public.quest_objectives
 for insert to authenticated with check (app_private.current_campaign_role(campaign_id)='gm');
create policy quest_objectives_update_gm on public.quest_objectives
 for update to authenticated using (app_private.current_campaign_role(campaign_id)='gm')
 with check (app_private.current_campaign_role(campaign_id)='gm');
create policy quest_objectives_delete_gm on public.quest_objectives
 for delete to authenticated using (app_private.current_campaign_role(campaign_id)='gm');

drop policy if exists faction_influence_manage_gm on public.faction_influence;
create policy faction_influence_insert_gm on public.faction_influence
 for insert to authenticated with check (app_private.current_campaign_role(campaign_id)='gm' and updated_by=(select auth.uid()));
create policy faction_influence_update_gm on public.faction_influence
 for update to authenticated using (app_private.current_campaign_role(campaign_id)='gm')
 with check (app_private.current_campaign_role(campaign_id)='gm' and updated_by=(select auth.uid()));
create policy faction_influence_delete_gm on public.faction_influence
 for delete to authenticated using (app_private.current_campaign_role(campaign_id)='gm');

comment on table public.faction_influence is
 'Campaign faction reputation/influence scores. Player-facing summaries follow row visibility; GM-only notes are stored separately.';