# Native Encounter and Combat Management

## Current data model

The encounter module uses the existing `creature_compendium` schema:

- `encounters`: encounter title, linked world page/session, visibility, status, round, and active initiative slot.
- `encounter_creatures`: creature or participant name, quantity, initiative, sort order, player visibility, and public condition/HP status.
- `encounter_creature_gm_state`: exact HP, AC, stat snapshot, modifications, and GM notes. RLS restricts this table to GMs.
- `creature_profiles`: reusable creature stat blocks.

No database migration is needed for manual participants because `encounter_creatures.profile_id` is nullable.

## Work in this phase

- Support manually entered combatants (player characters, allies, summons, and other non-compendium participants) in the initiative order.
- Keep exact HP and AC in the GM-only state table; only public condition/HP status is stored on the roster row.
- Validate current HP does not exceed maximum HP when adding a manual participant.
- Fix the creature search/filter selectors: the page used `creature-search` and `creature-filter`, while the JavaScript previously queried nonexistent `search` and `filter` IDs.

## Existing combat controls

The module already supports encounter planning, session/world-page links, creature profiles, initiative sorting, starting combat, advancing turns/rounds, updating HP and conditions, and revealing/hiding roster entries for players.

## Verification checklist

1. Open the creature module as GM and confirm the page loads without a JavaScript selector error.
2. Search and filter creature profiles.
3. Create a planned encounter and link it to a session or world page.
4. Add a compendium creature and a manual player character/custom combatant.
5. Start combat and verify initiative order and active-turn highlighting.
6. Advance turns and verify round increments at the end of the initiative order.
7. Update exact HP/AC and GM notes; confirm only public status/conditions are visible to players.
8. Reveal a roster row in a player-visible encounter and confirm it appears for a player.
9. Confirm a player cannot create encounters, add/remove participants, change visibility, or read GM combat state.

## Limits

The code and database policies can be reviewed statically, but authenticated GM/player end-to-end tests must be run in separate browser sessions. The project currently has no existing encounter rows, and the current 73 character records are NPCs rather than assigned player characters, so use a test encounter and manual participant to validate combat.
