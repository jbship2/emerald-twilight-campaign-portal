-- Restrict released campaign information to active members of its originating campaign.
-- Campaign owners and active GMs retain access to all records; active players and spectators
-- can read only released, non-expired player-facing information.
drop policy if exists campaign_information_read_gm_or_released on public.campaign_information;

create policy campaign_information_read_gm_or_released
on public.campaign_information
for select
to authenticated
using (
  app_private.current_campaign_role(campaign_id) = 'gm'
  or (
    app_private.current_campaign_role(campaign_id) in ('player', 'spectator')
    and released_at is not null
    and availability <> 'Expired'
  )
);
