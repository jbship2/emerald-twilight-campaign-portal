# Campaign Portal

A single home for a tabletop campaign: sign-in, invited members, world pages, session and character lists, maps, and GM controls. The goal is to make the campaign usable at the table while keeping unrevealed information private.

## Current foundation

- Supabase email magic-link sign-in
- Private campaigns with invited user accounts
- GM and player views
- Campaign member invite and removal flow
- World pages with Draft, GM, Members, and Public visibility
- Supabase row-level security enforces page visibility in the database
- Read-only session, character, and map lists scoped to campaign access
- Standard-array player character builder and quick NPC stat block generator; GMs can save generated sheets into the campaign cast
- Public, campaign-neutral preview; no campaign notes or Notion export are included

The database schema is in `supabase/SCHEMA_BLUEPRINT.sql`. The secure `campaign-access` Edge Function source is in `supabase/functions/campaign-access/index.ts`.

## Connect the app to Supabase

1. The project URL and browser-safe publishable key are now prefilled in the app. The publishable key is included in this public repo; Supabase marks this key type safe for browsers when row-level security is enabled. Never add a secret or service-role key to the app.
2. In Supabase **Authentication → URL Configuration**, add `https://jbship2.github.io/emerald-twilight-campaign-portal/` to the allowed redirect URLs. The invitation function uses this address.
3. Enable email sign-in in Supabase Auth. The app uses a sign-in link sent by email.
4. The publishable key in the page lets each player connect without pasting a key. The connection settings remain available if the project or key changes.

## Deploy the invitation function

The `campaign-access` Edge Function is deployed to the connected Supabase project with JWT verification enabled. Its source is `supabase/functions/campaign-access/index.ts`. Supabase provides its project URL and server-side secret to Edge Functions; the secret is never included in the browser or this public repository.

The function lets an authenticated GM invite Player or Spectator accounts. It checks the caller’s campaign role before using the admin API. A newly invited user’s campaign membership stays pending until they follow the email link. Existing verified accounts become members immediately. The logged-in user can only activate their own pending memberships.

## Host the preview

The static app is live at `https://jbship2.github.io/emerald-twilight-campaign-portal/`, published from the `main` branch root. The website itself is public; campaign data remains protected by sign-in and Supabase row-level security. If you change the app domain or path, update the invitation redirect in the Edge Function and add only the intended app URL to Supabase’s allowed redirects.

## Access model

Campaigns are private by default. A GM can invite a specific email and remove member access. GM-only and draft world pages stay out of player queries because database row-level security filters them; hiding controls in the browser is not the security boundary. Changing a page to **Members** or **Public** reveals it according to the selected level. Removing a player’s membership cuts off their campaign access.

## Campaign story engine

The Story Engine adds GM-managed quest and story-arc tracking, ordered objectives, and faction influence scores linked to campaign faction pages. Quest visibility and objective reads follow campaign visibility policies. GM-only quest secrets and faction agendas are stored in separate tables with GM-only row-level security policies; they are not returned by player-facing queries. The database migrations are `20261227220409_campaign_story_engine.sql` and `20261227220450_protect_campaign_story_gm_notes.sql`, and `20261227220500_reduce_story_rls_policy_overlap.sql`.

## Still to build

This is the first connected foundation, not yet a complete replacement for Notion or a full virtual tabletop. Session editing and RSVP, character advancement and combat automation, interactive map markers, forums, asset uploads, Notion import, and deeper campaign data management are future modules. The session, character, and map areas currently show data only.

## Privacy

This repository is public and contains generic starter content only. Do not commit private campaign exports, player personal details, passwords, Supabase secret keys, or service-role keys. Supabase publishable keys may be used in browser apps only with row-level security enabled and correctly configured.

## Phase 8 — Session Management & Preparation

- GM-only session preparation workspace: strong start, scenes, secrets and clues, fantastic locations, NPCs, monsters/encounters, treasure, and a live scratchpad.
- GM-only preparation notes and session notes are separated from player-facing session summaries.
- Session prep links to existing canonical campaign wiki records (locations, NPCs, factions, and other references).
- GM session outcomes can update quest and objective statuses atomically while recording the outcome.
- Player-facing summaries follow the parent session's visibility rules; GM prep, private notes, prep links, and outcomes remain GM-only under RLS.

Development references: Notion's **GM Session Preparation Dashboard**, **Session Notes Template**, **Single-Page Lazy DM Prep Template**, and **Campaign Timeline & Pacing**. OneDrive source references are in `DnD/1 campaign/1 Whosincharge`, including `1 C1 Lost Mine of Phandelver/DMnotes` party trackers and encounter sheets. Notion remains campaign canon; OneDrive material is supporting reference.


## Phase 9 — Rumor & Information Network

Adds a GM-facing rumor and intelligence workspace for rumors, leads, local knowledge, false information, plot clues, and background information. Each entry tracks player-facing wording, reliability, availability, campaign provenance, operation links, canon status, and player-knowledge state.

- Imports the existing 11 records from the canonical Notion Rumor & Information Database, retaining their Notion source URLs and private GM notes.
- Keeps GM-only notes, source provenance, operation references, and development status in a separate RLS-protected table.
- Keeps unreleased information invisible to players. Player access is limited to explicitly released, non-expired entries.
- Preserves the campaign clue philosophy: rumors are leads, not facts, and major secrets should have multiple independent discovery paths.
- Notion remains the campaign canon and reference source; the portal stores the operational copy used during play.


## Modular rules compendium

The Rules Compendium provides a versioned, data-driven reference library for the 2014 and 2024 rulesets. It separates content from character-builder logic and supports structured mechanics, prerequisites, source provenance, edition compatibility, and GM-approved campaign additions.

- 5e.tools is the sole external reference for character-option discovery and cross-checking. D&D Beyond and other third-party catalogs are not used as option sources.
- The source registry includes SRD 5.1 and SRD 5.2.1 with CC-BY-4.0 attribution metadata.
- Global rules entries must be published and marked with the open-content license; campaign entries are protected by campaign membership RLS and are managed by the GM.
- Campaign Homebrew is a standalone portal section for player proposals and GM approval. Approved entries are supplied to applicable Character Builder option lists; the builder does not host the homebrew workshop.
- See `docs/architecture/MODULAR_RULES_COMPENDIUM.md` for the data model, provenance rules, and access controls.

## Character builder catalog and save flow

The guided character builder now uses the edition-aware SRD catalog for searchable dropdowns and multi-selects covering subclasses, feats, spells, species, backgrounds, weapons, armor, tools, and equipment packs. It also loads GM-approved campaign options from the homebrew workflow and campaign rules catalog.

The GM can create a GM-managed character directly from the builder; player accounts continue to create player-owned characters through the atomic character-creation RPC. Character sheet saves preserve selected feats, spells, background grants, and equipment selections.

The builder now reads the existing 5etools v2.42.1 catalog directly. Campaign homebrew is managed separately in `homebrew.html` / `homebrew.js`; approved options flow into compatible builder selectors. In addition to the 2,659 existing global option records, 6,118 campaign-scoped 5etools option-reference records have been added for Emerald Twilight across 2014 and 2024. These records contain option names and compact source/edition/category/class associations, not full sourcebook entries or rules text.

## 5e.tools reference integration

The Rules Compendium and character builder link to the 5e.tools reference library, pinned to the audited v2.42.1 release (2026-12-25). Category-aware links cover classes/subclasses, feats, spells, backgrounds, species, equipment, creatures, conditions, languages, optional rules, vehicles, hazards, and actions.

The 5e.tools repository's software is MIT-licensed; that does not automatically license all game data in its repository. The portal imports compact option metadata only and does not copy sourcebook descriptions, full rules entries, art, or adventure content. Campaign option records retain their 5etools source identifiers and remain scoped to Emerald Twilight. Review source identifiers and edition compatibility before treating an option as legal for a character.

## 5etools reference and SRD catalog

The character builder uses the pinned [5etools v2.42.1 release](https://github.com/5etools-mirror-3/5etools-src/releases/tag/v2.42.1) as its sole external character-option reference. It now draws classes, subclasses, species/lineages, backgrounds, feats, spells, class/subclass features, optional features, and equipment choices from the existing Supabase rules catalog with edition filtering. See [the 5etools integration policy](docs/architecture/5ETOOLS_REFERENCE.md) for the catalog breakdown, provenance, and refresh procedure.

## Current 5etools option coverage

No separate 5etools deployment is required. The current builder reads the existing Supabase `rules_entries` catalog. The database contains 2,659 existing global option records and 6,118 additional campaign-scoped 5etools v2.42.1 reference records for Emerald Twilight (8,777 total). The campaign import includes classes, subclasses, backgrounds, species and subraces, feats, spells, class/subclass features, and optional features. Records retain edition and source identifiers and omit full sourcebook rules text.

The builder now uses catalog-driven class, subclass, species, background, feat, spell, feature, and equipment options. Some non-SRD choices still require the GM to verify their source rules and prerequisites in 5etools; this metadata import does not implement every class, species, feat, spell, or multiclass rule automatically.

