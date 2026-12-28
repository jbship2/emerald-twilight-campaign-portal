# 5etools reference and SRD catalog policy

## Pinned reference

- Project: [5etools source mirror](https://github.com/5etools-mirror-3/5etools-src)
- Release used for this catalog snapshot: [v2.42.1](https://github.com/5etools-mirror-3/5etools-src/releases/tag/v2.42.1)
- Published: 2026-12-25
- The release notes include a correction to how reprinted class/subclass spell lists are mapped. Keep this version pinned in the catalog provenance until a later release is reviewed and validated.

## What we use

5etools is the sole external reference used by this project for character-option discovery, JSON structure, source identifiers, edition flags, prerequisites, and class/subclass relationships. Do not use D&D Beyond or other third-party catalogs as option sources. The campaign builder uses catalog records in Supabase. 5etools is the sole external source for option discovery and metadata cross-checks; D&D Beyond and other third-party option catalogs are not used.

The imported dataset is deliberately restricted to records explicitly marked:
- `srd` for SRD 5.1 / 2014 rules.
- `srd52` for SRD 5.2.1 / 2024 rules.

The import stores option names and compact structured metadata needed by the UI (for example ability choices, class/subclass, level, spell level/school, equipment category, and prerequisites). It does not copy the full `entries` / descriptive rules text from 5etools.

## Licensing and attribution

The 5etools application source repository declares an MIT license. That license does not automatically license the third-party sourcebook text represented in the data files. The catalog therefore imports only SRD-flagged material and attributes it to Wizards of the Coast under the Creative Commons Attribution 4.0 International license.

- [5etools v2.42.1 release](https://github.com/5etools-mirror-3/5etools-src/releases/tag/v2.42.1)
- [Creative Commons Attribution 4.0](https://creativecommons.org/licenses/by/4.0/legalcode)
- [5etools MIT license](https://github.com/5etools-mirror-3/5etools-src/blob/v2.42.1/LICENSE.md)

Non-SRD sourcebook options must not be bulk-imported into the shared/global catalog. They may be added as campaign-specific homebrew or GM-approved content where the campaign has an appropriate basis to use them.

## Current integration

The global Supabase rules catalog now contains SRD 5.1 and SRD 5.2.1 records for:
- Classes, subclasses, and backgrounds.
- Species and 2014 subraces.
- Feats and spells.
- Class features, subclass features, and optional features.
- Weapons, armor, tools, base equipment, and additional SRD items.

The character builder reads the catalog with edition filtering and campaign homebrew approval checks. Class and subclass features are filtered by character class, selected subclass, and character level; earned class features are preselected for new characters. Spell options are filtered by class using the release's PHB/XPHB spell-source mappings. Long option lists include in-field search filters. Equipment and spell selections are persisted in the character sheet.

## Refresh procedure

1. Review the latest 5etools release notes and schema changes.
2. Compare the new source data with the pinned version.
3. Import only records carrying the correct SRD flag for the target edition.
4. Keep the sourcebook text out of the catalog; import only minimal structured metadata.
5. Preserve SRD 5.1 / SRD 5.2.1 attribution and update the pinned version in this document.
6. Validate edition filtering, class/subclass options, character saves, and RLS before publishing.
