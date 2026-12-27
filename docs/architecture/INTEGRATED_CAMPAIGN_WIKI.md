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
