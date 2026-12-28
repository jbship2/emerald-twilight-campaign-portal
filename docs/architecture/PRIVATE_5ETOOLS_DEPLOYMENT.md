# 5etools catalog integration (no separate deployment)

## Decision

The character builder uses the existing Supabase `rules_entries` catalog. A separate 5etools host or reference deployment is not part of this implementation. The pinned 5etools v2.42.1 release is the sole external source used to discover and cross-check character options.

## Implemented data update

The Emerald Twilight campaign has 6,118 campaign-scoped 5etools option-reference records. These records cover backgrounds, classes, feats, species/subraces, subclasses, spells, class/subclass features, and optional features across 2014 and 2024 editions.

They contain option names, source codes, edition, category, and limited relationships needed for selection. They do not contain full sourcebook entries, descriptive rules text, art, scans, or adventure content. The records are campaign-scoped and published to Emerald Twilight; they are not promoted to the global catalog.

The existing global catalog contains 2,659 additional compact option records. See [5etools reference and catalog policy](5ETOOLS_REFERENCE.md) for source-reference counts and the campaign import breakdown.

## Builder behavior

The current character builder reads the existing catalog with edition filtering and supports catalog-driven:
- Classes and subclasses.
- Species, subraces, and lineages.
- Backgrounds.
- Feats and optional features.
- Spells filtered by class associations.
- Class and subclass features filtered by class, subclass, and character level.
- Weapons, armor, tools, equipment, and equipment packs.

Long option lists support in-field filtering. Selected options are preserved in the saved character sheet.

## Boundaries and remaining work

- 5etools source identifiers must be reviewed by the GM; the upstream dataset contains a mixture of source types.
- The imported records are option metadata, not full rule implementations. Sourcebook-specific prerequisites, species/background grants, multiclassing, spell preparation, subclass effects, and level-up calculations need further validation or additional builder logic.
- The builder must keep 2014 and 2024 options distinct. A record's edition and source code remain attached to the catalog entry.
- Do not copy full sourcebook text, detailed proprietary entries, art, or adventure content into the public repository or shared catalog.
- Refresh only after auditing a later 5etools release and validating the schema, edition mappings, category counts, character saves, and RLS.

The 5etools software repository declares an MIT license, but that license does not automatically license third-party sourcebook content. Existing SRD records retain their separate CC-BY-4.0 attribution.
