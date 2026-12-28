# Modular rules compendium

## Purpose

The campaign portal uses a data-driven rules library rather than hard-coding every option into the character builder. The schema is designed to support 2014 and 2024 rules in parallel, campaign-specific variants, and later expansion without changing the underlying application model.

## Content and provenance

- **5e.tools** is a research and cross-check reference, not an ingestion source for proprietary book datasets.
- **SRD 5.1** is the 2014 open-content baseline and is recorded with its CC-BY-4.0 attribution.
- **SRD 5.2.1** is the 2024 open-content baseline and is recorded with its CC-BY-4.0 attribution.
- Original campaign rules and GM-approved homebrew are stored as campaign-scoped records.
- Every imported record should retain source, edition, version, license, attribution, source reference, and (where applicable) the exact source URL.
- Do not store copied non-SRD sourcebook text or proprietary book-derived data. Use short original summaries and citations to books the group owns.

## Data model

### `rules_sources`
Source registry: SRD releases, reference websites, and campaign sources. The 5e.tools row is explicitly marked `is_reference_only=true`.

### `rules_entries`
Versioned content records. Each entry has:
- `ruleset_version`: `2014`, `2024`, or `both`.
- `category`: rule, condition, species, background, class, subclass, feat, spell, equipment, weapon, armor, tool, language, creature, hazard, vehicle, optional rule, or other.
- `mechanics` and `prerequisites`: structured JSON for character-builder and game-system logic.
- `source_id`, `source_reference`, `source_url`, `content_license`, and `attribution_text`.
- `campaign_id`: null for globally reusable open-licensed entries; populated for campaign-specific content.
- `version` and `supersedes_id` for controlled updates and replacement history.

### `rules_entry_relations`
Links prerequisites, granted features, variants, replacements, synergies, and related entries without embedding all relationships in a single text field.

## Access controls

- Global entries are readable by authenticated users only when published and marked CC-BY-4.0.
- Campaign entries are readable by campaign GMs; members can read published entries released to the campaign.
- Only campaign GMs can create, edit, publish, archive, or delete campaign compendium entries.
- Player-submitted homebrew remains in the existing `campaign_homebrew` approval workflow; only approved submissions are exposed to members.

## User interface

The portal's Rules Compendium page supports searching, edition and category filtering, entry detail, approved homebrew browsing, and GM creation of campaign-specific entries. The character builder can progressively consume the same structured records for legal option filtering and derived character data.

## Attribution

This work includes material from the System Reference Document 5.1 (SRD 5.1) and System Reference Document 5.2.1 (SRD 5.2.1) by Wizards of the Coast LLC, available at https://www.dndbeyond.com/srd. Both are licensed under the Creative Commons Attribution 4.0 International License, available at https://creativecommons.org/licenses/by/4.0/legalcode.
