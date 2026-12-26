# Emerald Twilight portal audit and item catalog status

Date: 2026-12-25

## Repository and working state

- Audited the live repository `jbship2/emerald-twilight-campaign-portal`, default branch `main`, and the supplied local project snapshot.
- The local project directory is a ChatGPT project mirror, not a Git checkout. Its older `index.html` is a browser-local campaign desk. It is not the current production application source.
- The live repository is a static HTML/JavaScript single-page application with Supabase JS loaded from esm.sh and GitHub Pages hosting.
- Current changes are isolated on `codex/item-compendium-foundation`; no production branch changes or deployments were made.

## Existing live application

The live repository README and source show:

- Supabase email sign-in and private campaigns.
- Campaign owner, invited GM/player/spectator membership, and an Edge Function for invitations.
- Database-enforced visibility for world pages.
- Campaign reference library, character records and character sheets, session and map lists, campaign tools, GM controls, and campaign membership.
- The character-sheet feature has two migrations, including a later policy that limits full sheets to the character owner or a GM.

The README identifies the app as a foundation. It lists session editing and RSVP, character advancement and combat automation, interactive map markers, forums, asset uploads, Notion import, and deeper data management as future modules. The complete item catalog and inventory relationships were not present.

The repo includes a schema blueprint, the invitation Edge Function, and two character-sheet migrations. There was no checked-in hosted-database dump or verified campaign migration history available through the connector.

## Supabase access and safety

- The live app source points to project `kirqikufejgffprpzxdc`.
- Supabase project lookup, table listing, and migration listing for that project returned permission denied.
- The only project visible to the connected Supabase integration is `Home-Supply`. Its actual tables and migrations are for household inventory and Beyblade Hub. It is not the campaign database and was not changed.
- Production schema, data, and backups therefore remain unverified. No production SQL or data import was run.

## Campaign and source material

- Notion search found the Who’s in Charge campaign and master reference, an Item Database, and Neverwinter shop records. The Notion page-view connector returned a handoff response instead of readable page content, so it could not verify the full campaign canon or item database.
- The local campaign snapshot contains a curated selection, including Vaelitharion Ael'Quessir, Operation ECHO FORGE, the Forge of Spells, Wave Echo Cave, and a ley-line thread. It marks several entries as development, planned, limited, or GM-only. Those statuses should be preserved on any future import.
- No files under the local `sources/` tree were edited. The tree had no workbook copies available locally.

## OneDrive workbook extraction

Read-only text extraction results from `DnD/Database/`:

| Workbook | Extracted non-empty lines | Apparent data rows | Result |
| --- | ---: | ---: | --- |
| DNDGear.xlsx | 3,513 | 3,512 | CSV-like rows extracted |
| Items.xlsx | 76 | 75 | CSV-like rows extracted |
| Magicitems.xlsx | 0 | 0 | No readable text returned |
| Magicitems (2).xlsx | 0 | 0 | No readable text returned |

These are extraction line counts, not verified item totals. The connector flattened workbook content without dependable worksheet names, and it did not return content for either Magicitems workbook. Duplicate comparison, workbook sheet coverage, and normalized field-by-field import have not been completed. No source rows were inserted into the campaign database. The compendium import workflow preserves duplicate/incomplete input rows in a GM review queue once the new schema is installed.

## Changes in the feature branch

- Added `item-compendium.html` and `item-compendium.js`, linked from the live portal navigation.
- Added campaign-scoped item catalog fields for category, subcategory, type, description, mechanics JSON, cost/currency, weight, rarity, attunement, source, edition, crafting fields, artwork, tags, notes, visibility, archive status, review status, and source provenance.
- Added hierarchical, GM-managed categories and seeded the requested broad category families.
- Added relational tables for set components; recipe materials and tool/proficiency/location requirements; separate character, NPC, shop, location, quest, event, and faction item inventory; and links from items to campaign world pages.
- Added RLS policies and campaign consistency guards. Character owners may add visible catalog items to their own character inventory; catalog edits and non-character inventories remain GM-controlled.
- Added catalog search, category/type/rarity/cost/weight/craftable filters, sorting, detail sections, create/edit/duplicate/archive, and JSON import/export.
- Duplicate, incomplete, invalid, and category-unmapped JSON rows are staged with raw source payload for GM review. Import does not silently overwrite a catalog record.
- The item page uses the same Supabase project and browser session as the campaign portal.

## Verification performed

- JavaScript syntax check passed for `item-compendium.js` using Node `--check`.
- Reviewed the migration SQL against the repository schema blueprint and existing RLS helper names.
- No live DB integration, permission, CRUD, browser/mobile, or deployment test was possible because the campaign Supabase project is not accessible to the connected database integration and the branch is not deployed.
- The existing app’s automated workflow configuration was not present in the repository tree, so no repository CI run was available.

## Remaining work

1. Obtain authorized read access to the campaign Supabase project, then inspect its deployed schema, migration history, RLS, backups, and campaign data before applying these migrations.
2. Extract each workbook with worksheet boundaries or provide local copies. Repair working copies of malformed workbooks if needed; preserve originals.
3. Normalize every workbook row, keep conflicting versions in staging, compare duplicates across all sheets, and reconcile the staged set with the Notion Item Database.
4. Finish set-component and crafting-recipe forms, shop/NPC/location inventory views, and GM review/approval controls in the interface.
5. Run integration and permission tests against a safe development database, then open a deployment review only after those checks pass.

## Follow-up connector, source, and UI review (2026-12-26)

- The Supabase connector works through the account link named `DnD`. It lists project `kirqikufejgffprpzxdc` as `jbship2's Project` under organization `emerald-twilight-campaign-portal` (`zsaozxzhkhfqwcnusrsv`). The separate account link named `Primary` lists `jbship2's Org` but does not list this project. The requested org identity therefore remains unresolved.
- Read-only inspection found 14 public tables, all with RLS enabled. The deployed project contains 1 campaign, 387 world pages, 73 characters, and 73 character sheets. Its migration listing is empty. None of the item-compendium tables in this PR exist in the deployed public schema. The five PR migrations remain unapplied.
- No backup was created and no development branch/project was created. No database mutation or deployment was attempted. Schema and GM/player RLS tests remain blocked until the project/org mapping and safe development target are confirmed.
- The OneDrive folder `DnD/Database` contains 21 files. A local read-only text extraction artifact, `item_source_extraction.json`, preserves each file name, source item ID, source URL, size, and extracted text where available. Five files did not yield text (including one connector error); workbook text is flattened and does not reliably preserve worksheet names. This is not a verified sheet-by-sheet import.
- The Notion Item Database currently returns one row, “Orb of the Dreaming Dark,” marked Archived and explicitly documented as an outside-campaign example. It is not campaign canon and was not imported.
- The draft branch UI now includes item-set component entry, crafting recipe entry with one material and one requirement per save, character/NPC/shop/location inventory selection and removal, and GM controls to approve or mark staged import rows reviewed. These edits have not been browser- or database-tested. The PR remains a draft, and the existing campaign app behavior has not been verified against the deployed project.

## Development target follow-up (2026-12-26)

- The project owner confirmed that `kirqikufejgffprpzxdc` under organization `emerald-twilight-campaign-portal` is the intended project. The earlier org-name mismatch is resolved.
- Development branch creation was rejected because the organization's current plan supports branching only on Pro or above.
- The Supabase connector quoted a separate development project at $0/month, but project creation was rejected because the organization owner has reached the two active free-project limit. No existing project was paused or deleted.
- Production remains unchanged. Schema migrations, data imports, and GM/player RLS tests are still blocked until a safe development target is available.

## Custom-schema rollout (2026-12-26)

- After the campaign owner confirmed the intended project and requested separate schemas in the existing project, the five item-compendium migrations were applied to `item_compendium`. The existing `public` tables and campaign records were not altered.
- Nine item-compendium tables now exist, all with RLS enabled. The 84 seeded category rows are the only rows in the new schema; item, inventory, set, recipe, and staging tables contain no records.
- The Supabase Data API exposed-schema setting now includes `item_compendium`, `public`, and `graphql_public`. The compendium client code selects `item_compendium` for its item tables.
- A rollback SQL file is included at `supabase/rollbacks/item_compendium_schema_rollback.sql`. It is only safe before item data is imported; remove `item_compendium` from the Data API exposed schemas before running it.
- Runtime RLS and existing-app integration remain unverified. The database shows one campaign membership, in invited status, and no active player membership to use for an authenticated player-session test. No workbook records have been imported; the extraction limitations listed above remain.

## RLS probe follow-up (2026-12-26)

- A rollback-only GM insert probe first exposed a trigger-function bug: a shared trigger function resolved fields that do not exist on the table that fired it. The probe transaction rolled back without creating a row.
- Added and applied `item_compendium_trigger_record_fix`, which checks the trigger table before accessing table-specific fields.
- Repeated rollback-only probes then showed the campaign owner can insert a compendium item, while the invited player is denied by RLS. Both probes rolled back; the compendium item table remains empty. The GM sees the 84 seeded categories and the invited player sees none.
- No active player membership exists, so an active-player session test and end-to-end application test remain outstanding.


## Active-player RLS simulation (2026-12-26)

- Ran a single transaction-only simulation against the existing invited player account. Within the transaction, membership was temporarily activated and two synthetic item rows were inserted as the campaign owner: one with GM visibility and one with member visibility.
- Under the authenticated player claim, RLS returned exactly the member-visible row and hid the GM-only row. The campaign owner read both rows in a separate rollback-only probe.
- The transaction rolled back. Follow-up verification shows the original membership is still invited and the item table contains zero probe rows.
- This verifies database policy behavior with simulated JWT claims. It does not replace an end-to-end login/browser test for a real active player session.


## Application integration check (2026-12-26)

- Compared the item client’s table and column references with the deployed `item_compendium` schema. All nine queried table shapes match the client’s current selects and writes for item catalog, categories, set components, recipe/material/requirement, inventory, and import staging.
- Ran a rollback-only database exercise using the campaign owner’s authenticated claim. Catalog creation, set component creation, crafting recipe/material/requirement creation, character/NPC/shop/location inventory creation, and staging-row creation all succeeded. The exercise rolled back; no probe rows were retained.
- The review found two client defects and fixed them on this branch: editing a catalog item now preserves its selected category, and GM inventory item choices now include GM-only items.
- Browser testing of the PR UI is blocked because the GitHub Pages item URL returns 404. The current draft branch is not deployed. No browser CRUD test or end-to-end app sign-in test has been completed; the DB exercise verifies backend policies and constraints only.
- Recipe creation is available, but recipe editing/deletion is still not implemented. Workbook import, with source sheet boundaries and provenance reconciliation, also remains outstanding.


## Item workflow completion pass (2026-12-26)

- Extended the draft item UI with set-component editing and removal; crafting recipe create/edit/delete controls; repeatable recipe material and requirement rows; and inventory quantity/equipped updates and removal.
- GMs can assign GM-only catalog items to inventories. Editing an item preserves its category.
- JSON imports now reject files without an item array and normalize string or array tags before rendering. Invalid array rows are staged as JSON objects rather than violating the staging table's object constraint.
- Rechecked JavaScript parsing and duplicate HTML IDs: parse passed and no duplicate IDs were found.
- Rechecked live data after the create-path probe; the schema still has 84 categories and zero item, set, recipe, inventory, or staging rows.
- A later rollback-only update/delete probe reached a connector confirmation timeout and was not retried. Those UI edit/delete paths are therefore implemented but not database-verified. Browser testing remains blocked by the public item page returning 404 while the PR branch is not deployed.
- Supabase security advisor reported the existing project-level warning that leaked-password protection is disabled. Performance advisor also reported unindexed foreign keys and multiple permissive RLS policies; many findings predate this schema and no advisor changes were applied.
