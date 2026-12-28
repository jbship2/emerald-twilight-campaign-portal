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
- Player-submitted homebrew remains in the existing `campaign_homebrew` approval workflow; only approved submissions are exposed to members.

## User interface

The portal's Rules Compendium page supports searching, edition and category filtering, entry detail, approved homebrew browsing, and GM creation of campaign-specific entries. The character builder can progressively consume the same structured records for legal option filtering and derived character data.

## Attribution

This work includes material from the System Reference Document 5.1 (SRD 5.1) and System Reference Document 5.2.1 (SRD 5.2.1) by Wizards of the Coast LLC, available at https://www.dndbeyond.com/srd. Both are licensed under the Creative Commons Attribution 4.0 International License, available at https://creativecommons.org/licenses/by/4.0/legalcode.

## Seeded character-builder catalog

The initial 270-row seed has been superseded by a pinned 5etools v2.42.1 SRD-only catalog. The global Supabase catalog currently exposes **2,659 published option records**:

| Category | 2014 / SRD 5.1 | 2024 / SRD 5.2.1 |
|---|---:|---:|
| Classes | 12 | 12 |
| Subclasses | 12 | 12 |
| Backgrounds | 1 | 4 |
| Species / subraces | 13 | 9 |
| Feats | 1 | 17 |
| Spells | 302 | 322 |
| Class, subclass, and optional features | 386 | 391 |
| Weapons | 62 | 63 |
| Armor and shields | 36 | 31 |
| Tools | 40 | 38 |
| Equipment and items | 452 | 443 |

- The catalog stores compact option names and structured metadata, not full sourcebook descriptions.
- 5etools `srd` flags identify SRD 5.1 records; `srd52` flags identify SRD 5.2.1 records.
- Background records include ability choices, origin feats, proficiencies, languages, and starting-equipment metadata.
- Class and subclass features include class, subclass, and level metadata, allowing the builder to filter features to the selected character and level.
- Spells, equipment, feats, species, subclasses, and optional features are loaded from Supabase with edition filtering. Spell choices are filtered against the class mappings in the pinned PHB/XPHB spell-source index. Player-visible published global records are readable under RLS.
- The builder paginates catalog reads so the full catalog is not truncated by the API's per-request row cap.
- Long dropdowns and multi-selects have in-field search filters. Earned class/subclass features are preselected by class, subclass, and character level. Selected feats, class features, optional features, spells, and equipment are included in the saved character sheet.

Non-SRD sourcebook content is not bulk-imported. The GM can add campaign-specific records or approve player proposals when appropriate. See [5etools reference and SRD catalog policy](5ETOOLS_REFERENCE.md) for the pinned release, licensing, attribution, and refresh procedure.

## 5e.tools reference integration

Audited upstream reference: [5etools-mirror-3/5etools-src v2.42.1](https://github.com/5etools-mirror-3/5etools-src/releases/tag/v2.42.1), released 2026-12-25.

- The Rules Compendium now provides direct category links for classes/subclasses, feats, spells, backgrounds, species/races, equipment, creatures, conditions, languages, optional rules, vehicles, hazards, and actions.
- Each compatible rules entry offers a category-aware “Cross-check in 5e.tools” link. The character builder footer pins its reference links and release notes to the audited release.
- The release notes include a fix to the spells page's handling of reprinted classes/subclasses. Our own catalog should likewise keep edition, source, class association, and reprint/supersession relationships explicit rather than infer them from display names.
- v2.42.1 also includes subclass-copy generation support for homebrew classes; this is a useful future design reference for the campaign's GM homebrew workflow.
- The upstream repository reports MIT licensing for its software. That license does not automatically license every rules-data record included in the repository. Do not copy non-SRD book text, mechanics datasets, art, or adventure content into this portal. Continue to use SRD 5.1 / 5.2.1 for globally reusable rules, and store only original / GM-approved campaign material beyond that.
- The 5e.tools source registry record is marked reference-only and pinned to v2.42.1. Update it only after auditing a later release and checking its changelog and data/source boundaries.

The portal intentionally links out to 5e.tools rather than embedding or mirroring its entire application. This keeps our campaign data, player accounts, and GM approvals under our control while giving players a reliable route to the broader reference library.
