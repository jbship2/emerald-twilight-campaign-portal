# Private 5etools reference deployment and character-builder integration

## Objective

Provide the Emerald Twilight campaign with broad 5e character-option coverage while keeping the campaign portal's own character records, approval workflow, and rules logic under campaign control.

The portal already has a pinned SRD catalog (5etools v2.42.1 metadata; SRD 5.1 and SRD 5.2.1 only) and a guided character builder. This integration extends that foundation; it does not replace the existing catalog or migrate campaign data.

## Target architecture

1. **Portal character builder** — the authoritative place to create, save, advance, and share campaign characters.
2. **Supabase rules catalog** — global open-licensed SRD records plus campaign-scoped GM-approved records. Preserve source, edition, prerequisites, mechanics, and relationships.
3. **Private 5etools reference instance** — a separately hosted copy of the 5etools application for browsing the wider reference library. It is a reference destination, not a source for bulk copying non-SRD records into the portal.
4. **Campaign homebrew workflow** — player proposals and GM-approved campaign-specific options. Store original descriptions and structured mechanics authored or supplied by the GM, with source/provenance notes where applicable.

## Coverage model

| Option family | Portal-native builder | Wider reference |
|---|---|---|
| Classes and subclasses | SRD catalog + GM-approved campaign entries | 5etools reference |
| Species, lineages, backgrounds | SRD catalog + GM-approved campaign entries | 5etools reference |
| Feats and optional features | SRD catalog + GM-approved campaign entries | 5etools reference |
| Spells and class spell lists | SRD catalog + edition/class metadata + GM-approved entries | 5etools reference |
| Equipment, weapons, armor, tools | SRD catalog + GM-approved entries | 5etools reference |
| Multiclass, variant, and optional rules | Add structured portal logic in dedicated builder phases; cite source | 5etools reference |
| Character sheet rules automation | Portal-native; validate against selected ruleset and campaign options | Cross-check only |

A 5etools link is not the same as a selectable portal option. A non-SRD option becomes selectable in the portal only after the GM adds an original/authorized campaign entry with sufficient structured mechanics, or an appropriate open license is verified.

## Deployment requirements for the private reference

- Pin the reference application to the audited v2.42.1 release initially.
- Host it separately from GitHub Pages, behind an access control boundary (private network/VPN or authenticated reverse proxy). Do not expose the instance or its data directory as an unrestricted public service.
- Keep the reference deployment's data files separate from the portal repository and Supabase.
- Do not commit sourcebook data, book scans, art, tokens, or adventure content to this public repository.
- Keep the reference URL in deployment configuration rather than hard-coding a personal/private address in source control.
- Restrict access to the user's own lawful reference materials and follow the applicable 5etools and publisher terms. Ownership of a book does not by itself grant redistribution rights.

The current GitHub Pages portal is a public static application shell. Its campaign data is protected by Supabase authentication and row-level security. A private reference host must therefore have its own access controls; Supabase RLS does not protect a separate 5etools host.

## Builder integration sequence

### Phase A — preserve and verify the current catalog

- Keep the current 2,659 published SRD records and their source/edition metadata.
- Validate the current catalog against the pinned v2.42.1 source snapshot.
- Test class/subclass/feature prerequisites, spell-to-class mappings, equipment selections, and 2014/2024 filtering.
- Keep catalog queries paginated and ensure only published global records and approved campaign records reach player controls.

### Phase B — introduce a structured campaign option workflow

For every GM-added option, capture:
- display name and category;
- ruleset version and compatibility;
- source title and page/reference, where applicable;
- a concise original summary;
- structured mechanics and prerequisites;
- class, subclass, level, spell list, proficiency, and equipment relationships as applicable;
- approval status, author, reviewer, and timestamps.

Do not use the approval workflow as a way to upload or reproduce complete proprietary sourcebook entries. GM approval is a campaign permission gate, not a copyright license.

### Phase C — complete builder mechanics

Implement and test in separate increments:
- multiclass eligibility, level split, proficiency, spell slots, and class feature grants;
- feats and prerequisite validation;
- species/background grants and choice resolution;
- spell preparation/known-spell rules and subclass-granted spells;
- equipment packs, starting wealth, armor/shield calculations, and attunement/inventory;
- advancement and level-up workflows;
- character sheet audit trail and recalculation when ruleset or options change.

Keep 2014 and 2024 rules paths distinct where mechanics differ. Do not silently convert a saved character between editions.

### Phase D — link private reference context

Once the private reference host is deployed, add its base URL as a deployment setting and expose category-specific links from the builder and rules compendium. The portal should open the matching reference category without attempting to scrape or import proprietary data at runtime.

## Validation gates

A phase is not complete until:
- the portal loads the full applicable catalog without API truncation;
- a player cannot see pending or rejected campaign options;
- a player cannot edit GM-owned entries or another player's character;
- class, subclass, level, and ruleset filters return only valid options;
- save/resume preserves all selections and source references;
- 2014 and 2024 characters retain their own mechanics;
- no private sourcebook data or secrets are present in Git history or public deployment output.

## Current status and limits

- The portal currently has an SRD-only catalog of 2,659 published option records, not every option in every 5e sourcebook. 5etools is the sole external reference for discovering and cross-checking character options; D&D Beyond is not used.
- The current builder has a guided character-creation and save flow. Full multiclass and complete advancement automation are not yet established by this document.
- The private 5etools host has not yet been provisioned. The user must choose/provide an environment that can host a private static application and enforce access control before a private deployment URL can be configured.
- This document defines the implementation boundary and phased work; it does not claim that a private host or additional non-SRD options have already been deployed.
