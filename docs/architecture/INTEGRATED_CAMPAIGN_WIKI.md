# Integrated Campaign Wiki

## Purpose

The campaign wiki is the shared knowledge layer for locations, NPCs, factions, clues, items, rules, operations, and other campaign reference records. Existing imported campaign pages remain intact.

## Current data model

- `world_pages` stores page content, type, summary, parent/child hierarchy, visibility, canon status, and source URL.
- `world_page_revisions` stores GM-only snapshots of prior page title, body, visibility, editor, and revision number.
- `characters.world_page_id` connects a character record to its associated wiki page.
- Creature quest links and item compendium links are already separate relationship tables and can be surfaced in later integration work.

## Work in this phase

- Add GM editing for existing wiki pages.
- Before each edit, save the previous title, body, and visibility to the GM-only revision table.
- Show revision history only in the GM view.
- Support parent/child page hierarchy and reject parent selections that would create circular page trees.
- Add canon status and source URL editing.
- Show child pages and characters linked through `characters.world_page_id` on a page detail view.

## Visibility

World-page visibility continues to be enforced by Supabase RLS. The UI does not replace database authorization. GM-only revision history is queried only for GM accounts, and the revisions table has GM-only read and insert policies.

## Verification checklist

1. Open a wiki page as GM and edit its title, summary, content, canon status, source, and visibility.
2. Confirm an edit creates a revision containing the previous title, body, and visibility.
3. Confirm revision history is visible to the GM but unavailable to players.
4. Add a child page and verify parent/child navigation.
5. Attempt to make a page its own parent or select one of its descendants as parent; the app should reject the cycle.
6. Link a character to a world page and confirm it appears under Linked characters.
7. Confirm player users only see pages allowed by RLS and cannot edit records or view revision history.

## Limits

Static review confirms the UI and existing database policies are aligned. Browser-based GM/player verification is still required. This phase does not change existing page visibility or bulk-publish any imported campaign records.

## Relationship browser and campaign timeline

- The Relationships view reads existing item-to-world-page links from `item_compendium.campaign_item_links` and creature-to-world-page links from `creature_compendium.creature_quest_links`.
- GMs can create item and creature links from the relationship view. Link rows remain in their existing tables; no new relationship schema was introduced.
- Item links follow the existing RLS rule: GM access, or access only when both the item and linked world page are visible to the member.
- Creature-to-quest links remain GM-only under the existing RLS policy. The interface does not expose GM-only relationship rows to players.
- The Campaign Timeline combines dated sessions with `calendar_events`. GMs can add story, world, deadline, and lore events with GM-only or member visibility.
- Session history and calendar events are loaded up to 500 rows for chronological display.

## Verification checklist

1. As GM, open Relationships and confirm item and creature selectors populate from visible campaign records.
2. Create one item link and one creature link, then confirm both appear in the connected-record list.
3. Open a linked world page and confirm navigation reaches the selected page.
4. As a player, confirm GM-only creature links and GM-only items/pages are not exposed.
5. As GM, add one GM-only and one member-visible timeline event.
6. Confirm the GM sees both events, while a player sees only the member-visible event.
7. Confirm scheduled sessions appear in chronological order alongside calendar events.

## Current database baseline

At implementation time, the campaign had 1,863 non-archived item records, 20 non-archived creature profiles, and zero item links, creature quest links, or calendar events. Existing records were not modified by this phase.

## Linked chronology

- Calendar events now support an optional `world_page_id` reference to a campaign wiki record.
- Session records use the existing `location_page_id` field to link sessions to a location, quest, NPC, faction, or story-arc wiki record.
- The timeline and Sessions view show a navigation link only when the referenced wiki page is already visible to the signed-in user. Existing RLS policies remain authoritative.
- The additive migration `20261227213800_link_timeline_events_to_world_pages.sql` adds a nullable foreign key and partial index. Existing event records are unchanged.
- GM event and session forms can optionally select a related wiki record. The relationship can be left blank.

## Linked chronology

- Calendar events now support an optional `world_page_id` reference to a campaign wiki record.
- Session records use the existing `location_page_id` field to link sessions to a location, quest, NPC, faction, or story-arc wiki record.
- The timeline and Sessions view show a navigation link only when the referenced wiki page is already visible to the signed-in user. Existing RLS policies remain authoritative.
- The additive migration `20261227214109_link_timeline_events_to_world_pages.sql` adds a nullable foreign key and partial index. Existing event records are unchanged.
- GM event and session forms can optionally select a related wiki record. The relationship can be left blank.
