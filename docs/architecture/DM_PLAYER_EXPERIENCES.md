# DM and Player Experience Architecture

## Decision

The application uses two role-specific experiences over one shared campaign data model:

- **DM Workspace**: campaign administration, session preparation, GM controls, content creation, NPC management, encounter control, and private campaign records.
- **Player Portal**: player-facing campaign home, released wiki content, sessions, characters, maps, and player-visible encounter information.

The experience is selected from the authenticated user's active campaign membership. Campaign owners are treated as GMs. Active membership roles are evaluated from `campaign_memberships`; user-editable profile metadata is not used for authorization.

## Navigation boundaries

| Capability | GM | Player / spectator |
|---|---:|---:|
| Campaign home | Yes | Yes |
| DM screen / Player view | Yes | Yes |
| Sessions | Yes | Released sessions only |
| Campaign tools and content generators | Yes | No |
| Campaign wiki | All authorized records | Public/member records allowed by RLS |
| Creature compendium | GM-authorized records | Player-visible records allowed by RLS |
| Encounter management | Full control | Published encounter/roster view only |
| Character records | Manage all campaign characters | Own sheet and permitted public character data |
| Maps and locations | All authorized maps | Released maps and locations |
| Member administration | Yes | No |
| GM controls and reveal workflow | Yes | No |
| GM encounter state and notes | Yes | No |

## Database security model

The browser UI is a convenience layer, not the security boundary. Supabase RLS remains authoritative.

- Campaign role checks use `app_private.current_campaign_role(campaign_id)`.
- Visibility checks use `app_private.can_view_campaign_record(campaign_id, visibility)`.
- Creature encounter records have GM-only write policies.
- Encounter roster rows are selectable by players only when `visible_to_players = true` and the parent encounter is visible to that campaign member.
- `encounter_creature_gm_state` and `encounter_gm_notes` have GM-only policies.
- Player-facing inventory and character access is limited by ownership and record visibility policies.

## Implementation notes

The main portal navigation now renders as a DM Workspace or Player Portal according to the active campaign role. Player navigation omits campaign tools, member administration, and GM controls. A client-side route guard returns non-GM users to the player view if they attempt to select those tabs directly.

No database migration is required for this first interface split: the inspected project already has the role and visibility helpers, RLS-enabled encounter tables, and separate GM encounter-state tables.

## Verification checklist

1. Sign in as the campaign owner or an active GM and confirm the DM Workspace navigation appears.
2. Sign in as an active player and confirm the Player Portal navigation appears without GM controls or member administration.
3. Confirm a player cannot read GM-only world pages or creature profiles.
4. Confirm a player can read only visible encounter roster rows.
5. Confirm a player cannot read or modify GM encounter state or GM notes.
6. Confirm a player can access only their own character sheet and authorized shared character data.
7. Confirm GM operations still work after the navigation split.

## Current scope

This change separates the first-level experiences without duplicating the database or creating a second application. Future work can deepen each dashboard and add dedicated player-facing encounter controls while preserving the shared campaign model.
