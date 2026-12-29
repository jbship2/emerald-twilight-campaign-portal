-- Ensure GM character assignment targets only active player memberships in the same campaign.
-- Owners may continue editing their own player characters without changing ownership.
drop policy if exists characters_edit_gm_or_owner on public.characters;

create policy characters_edit_gm_or_owner
on public.characters
for update
to authenticated
using (
  app_private.current_campaign_role(campaign_id) = 'gm'
  or (
    owner_user_id = (select auth.uid())
    and app_private.can_contribute_to_campaign(campaign_id)
  )
)
with check (
  (
    app_private.current_campaign_role(campaign_id) = 'gm'
    and (
      owner_user_id is null
      or (
        kind = 'player_character'
        and exists (
          select 1
          from public.campaign_memberships m
          where m.campaign_id = characters.campaign_id
            and m.user_id = characters.owner_user_id
            and m.role = 'player'
            and m.status = 'active'
        )
      )
    )
  )
  or (
    owner_user_id = (select auth.uid())
    and kind = 'player_character'
    and visibility in ('draft', 'members')
    and app_private.can_contribute_to_campaign(campaign_id)
  )
);
