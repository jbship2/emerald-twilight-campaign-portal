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
