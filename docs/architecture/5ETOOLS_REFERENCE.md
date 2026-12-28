# 5etools reference and catalog policy

## Pinned reference

- Project: [5etools source mirror](https://github.com/5etools-mirror-3/5etools-src)
- Release used for this catalog snapshot: [v2.42.1](https://github.com/5etools-mirror-3/5etools-src/releases/tag/v2.42.1)
- Published: 2026-12-25
- The release notes include a correction to reprinted class/subclass spell-list mapping. Keep this version pinned until a later release is reviewed and validated.

## Source policy

5etools is the sole external reference for character-option discovery, source identifiers, edition flags, class/subclass relationships, and cross-checking. Do not use D&D Beyond or other third-party catalogs as option sources.

The catalog stores compact option metadata. It does not import the full `entries` arrays, sourcebook descriptions, art, scans, or adventure text. Campaign-scoped reference records include option names, source codes, edition, category, and limited relationships needed for selection (such as class/subclass and spell-to-class associations). They are not a substitute for the rules text; players and the GM should cross-check selected options against the cited 5etools source.

## Current catalog state

The existing global catalog contains **2,659 records**. Its current source-reference breakdown is:

| Source reference | Records |
|---|---:|
| PHB | 948 |
| XPHB | 956 |
| DMG | 336 |
| XDMG | 353 |
| SRD 5.1 | 33 |
| SRD 5.2.1 | 33 |
| **Total** | **2,659** |

Although source references use PHB, XPHB, DMG, and XDMG identifiers, all 2,659 global records carry CC-BY-4.0 licensing and are part of the SRD 5.1 / SRD 5.2.1 open-content catalog. The source code identifies the upstream 5etools source file; it does not imply that the global records contain non-SRD sourcebook content.

For Emerald Twilight, **6,118 additional campaign-scoped 5etools v2.42.1 option-reference records** were imported and published in the campaign catalog:

| Category | 2014 | 2024 | Total |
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

The campaign records are scoped to Emerald Twilight; they are not global records. They retain 5etools source codes and edition classification. The source dataset includes a mixture of source types, so the GM should review source identifiers and campaign compatibility before approving an option for actual play.

## Licensing and attribution

The 5etools application source repository declares an MIT license. That license does not automatically license third-party sourcebook text or every rules-data record in the repository. This integration intentionally excludes full sourcebook entries and descriptive text. The existing SRD 5.1 / SRD 5.2.1 records retain their Wizards of the Coast attribution under CC-BY-4.0.

- [5etools v2.42.1 release](https://github.com/5etools-mirror-3/5etools-src/releases/tag/v2.42.1)
- [Creative Commons Attribution 4.0](https://creativecommons.org/licenses/by/4.0/legalcode)
- [5etools MIT license](https://github.com/5etools-mirror-3/5etools-src/blob/v2.42.1/LICENSE.md)

Do not add full non-SRD sourcebook text, proprietary descriptions, art, or adventure content to the public repository or the shared catalog. Keep campaign options campaign-scoped and retain source provenance.

## Builder integration

The character builder reads the existing Supabase `rules_entries` catalog. Its option lists are edition-filtered and include catalog-driven classes, subclasses, species/lineages, backgrounds, feats, spells, class/subclass features, optional features, weapons, armor, tools, equipment, and packs. The catalog is paginated to avoid API row-cap truncation. Spell choices are filtered by the class associations recorded in the catalog; subclass features are filtered by class, selected subclass, and level.

The import provides selectable option metadata, not complete automated rules support. Sourcebook-specific prerequisites, background grants, species traits, spell preparation rules, subclass features, multiclassing, and level-up effects still require validation or additional builder logic. The GM should verify any non-SRD choice against its 5etools source before approving it for a character.

## Refresh procedure

1. Review the latest 5etools release notes and data schema changes.
2. Compare the new source data with the pinned v2.42.1 snapshot.
3. Extract option names and only the compact metadata required for catalog selection.
4. Preserve edition, source code, class/subclass association, level, and prerequisite indicators where available.
5. Do not copy full sourcebook entries, descriptive rules text, art, or adventure content.
6. Keep non-SRD option records campaign-scoped; do not silently promote them to the global catalog.
7. Validate edition filtering, category selection, spell/class associations, character saves, and RLS before publishing a refresh.
