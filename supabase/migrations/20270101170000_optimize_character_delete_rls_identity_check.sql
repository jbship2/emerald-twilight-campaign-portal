-- Phase 10.5: evaluate the caller identity once per statement, not once per row.
-- Preserve the existing GM and player-owner authorization predicates.
drop policy if exists characters_delete_gm_or_owner on public.characters;

create policy characters_delete_gm_or_owner
on public.characters
for delete
to authenticated
using (
  app_private.current_campaign_role(campaign_id) = 'gm'
  or (
    owner_user_id = (select auth.uid())
    and kind = 'player_character'::character_kind
    and app_private.can_contribute_to_campaign(campaign_id)
  )
);
