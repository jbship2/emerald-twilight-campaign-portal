# Modular rules compendium

## Purpose

The campaign portal uses a data-driven rules library rather than hard-coding every option into the character builder. The schema is designed to support 2014 and 2024 rules in parallel, campaign-specific variants, and later expansion without changing the underlying application model.

## Content and provenance

- **5e.tools is the sole external reference** for character-option discovery and cross-checking. D&D Beyond and other third-party catalogs are not used as option sources.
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
- Player-submitted homebrew is managed in the standalone Campaign Homebrew section (`homebrew.html` / `homebrew.js`) using the `campaign_homebrew` approval workflow. Only approved submissions are exposed to members and compatible Character Builder selectors.

## User interface

The portal's Rules Compendium page supports searching, edition and category filtering, entry detail, approved homebrew browsing, and GM creation of campaign-specific entries. The character builder can progressively consume the same structured records for legal option filtering and derived character data.

## Attribution

This work includes material from the System Reference Document 5.1 (SRD 5.1) and System Reference Document 5.2.1 (SRD 5.2.1) by Wizards of the Coast LLC, available at https://www.dndbeyond.com/srd. Both are licensed under the Creative Commons Attribution 4.0 International License, available at https://creativecommons.org/licenses/by/4.0/legalcode.

## Seeded character-builder catalog

The existing global rules catalog contains **2,659 published SRD / CC-BY-4.0 option records**. Its source-reference breakdown is PHB (948), XPHB (956), DMG (336), XDMG (353), SRD 5.1 (33), and SRD 5.2.1 (33). The PHB/DMG identifiers identify the upstream 5etools data files; all global records carry CC-BY-4.0 attribution and are part of the open-content catalog.

The Emerald Twilight campaign now contains **6,118 additional campaign-scoped 5etools v2.42.1 option-reference records**, bringing the combined catalog to **8,777 records**.

| Campaign option category | 2014 | 2024 | Total |
|---|---:|---:|---:|
| Backgrounds | 100 | 70 | 170 |
| Classes | 18 | 1 | 19 |
| Feats | 211 | 88 | 299 |
| Species and subraces | 225 | 21 | 246 |
| Subclasses | 159 | 72 | 231 |
| Spells | 1,018 | 620 | 1,638 |
| Class, subclass, and optional features | 1,263 | 318 | 1,581 |
| Equipment and items | 1,294 | 324 | 1,618 |
| Weapons | 201 | 31 | 232 |
| Armor and shields | 38 | 2 | 40 |
| Tools | 39 | 5 | 44 |
| **Total** | **4,566** | **1,552** | **6,118** |

- Campaign records retain their 5etools source identifiers, ruleset edition, category, and compact selection relationships. They do not include full sourcebook descriptions or rules text.
- Campaign records are scoped to Emerald Twilight rather than added as global rules. The source dataset contains a mixture of source types; source identifiers should be reviewed by the GM before treating an option as legal for play.
- Species and subrace metadata are distinguished so the builder can offer lineage choices under the matching species.
- Background metadata already present in the global catalog is used for known SRD backgrounds. Other sourcebook backgrounds remain reference options and require the GM/player to verify their grants in 5etools.
- Class/subclass features are filtered by class, subclass, edition, and level. Spell options are filtered by class associations from the pinned spell-source mapping.
- The builder paginates catalog reads and uses in-field search filters for long option lists. Selected feats, class features, optional features, spells, and equipment are persisted in the character sheet.

The import is a selectable metadata catalog, not a complete rules engine. Multiclassing, all sourcebook-specific prerequisites, all species/background grants, and every spell or feature interaction still require additional rule logic or GM verification. See [5etools reference and catalog policy](5ETOOLS_REFERENCE.md) for source boundaries and refresh procedures.

## 5e.tools reference integration

Audited upstream reference: [5etools-mirror-3/5etools-src v2.42.1](https://github.com/5etools-mirror-3/5etools-src/releases/tag/v2.42.1), released 2026-12-25.

- The Rules Compendium now provides direct category links for classes/subclasses, feats, spells, backgrounds, species/races, equipment, creatures, conditions, languages, optional rules, vehicles, hazards, and actions.
- Each compatible rules entry offers a category-aware “Cross-check in 5e.tools” link. The character builder footer pins its reference links and release notes to the audited release.
- The release notes include a fix to the spells page's handling of reprinted classes/subclasses. Our own catalog should likewise keep edition, source, class association, and reprint/supersession relationships explicit rather than infer them from display names.
- v2.42.1 also includes subclass-copy generation support for homebrew classes; this is a useful future design reference for the campaign's GM homebrew workflow.
- The upstream repository reports MIT licensing for its software. That license does not automatically license every rules-data record included in the repository. The portal stores compact option metadata only and does not copy full non-SRD sourcebook text, detailed proprietary rules entries, art, or adventure content. Campaign-scoped option references retain their source identifiers and require GM review.
- The 5e.tools source registry record is marked reference-only and pinned to v2.42.1. Update it only after auditing a later release and checking its changelog and data/source boundaries.

The portal intentionally links out to 5e.tools rather than embedding or mirroring its entire application. This keeps our campaign data, player accounts, and GM approvals under our control while giving players a reliable route to the broader reference library.
