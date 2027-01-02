# Campaign Portal

Campaign Portal is a campaign-neutral workspace for tabletop roleplaying campaigns. It provides GM authoring tools and player-facing views while keeping unreleased campaign material protected by Supabase row-level security (RLS).

**Live application:** https://jbship2.github.io/emerald-twilight-campaign-portal/  
**Repository:** https://github.com/jbship2/emerald-twilight-campaign-portal

## Current capabilities

### Campaign access and world library
- Email magic-link sign-in and invitation-based campaign membership.
- GM, Player, and Spectator role model.
- Campaign-scoped world pages for locations, NPCs, factions, lore, and related records.
- Draft, GM-only, member, and public visibility controls.
- GM campaign library and role-appropriate player dashboard.

### Characters and rules
- 2014 and 2024 D&D ruleset support, with 2024 as the primary builder workflow.
- Character creation, ownership and assignment, persistent character sheets, export/import, and level-up workflows.
- Inventory and equipment connections.
- Edition-aware rules catalog and campaign homebrew proposal/review workflow.
- 5e.tools v2.42.1 reference integration for option discovery and cross-checking.

The imported 5e.tools option records include compact metadata and source references; they are not full sourcebook entries or complete automated implementation of every prerequisite and rule. GMs and players must verify non-SRD options against the applicable source rules.

### Campaign operations
- GM session preparation, player-facing session summaries, and atomic session outcomes that can update quests/objectives and apply faction, regional, discovery, or timeline consequences.
- Quests, ordered objectives, story arcs, and faction influence.
- Rumors, leads, clues, local knowledge, reliability, provenance, and release controls.
- Creature compendium, campaign encounters, combatants, and initiative tracking.
- World events and the Calendar of Harptos campaign timeline.
- GM-managed journeys with ordered stops, travel modes, estimated/actual durations, status, and in-world dates.
- Player-facing discoveries linked to journeys and world pages.
- Regional conditions with category, severity, active/inactive state, linked locations, visibility, and Calendar of Harptos effective dates. Visible regional conditions are included in the campaign timeline.

## Roadmap status

| Phase | Scope | Status |
|---|---|---|
| 10.3 | Character management, ownership, sheets, advancement, and inventory | Substantially implemented |
| 10.4 | Creature, encounter, combat, and visibility integration | Implemented and live-tested |
| 10.5 | Security and performance review | Targeted database and performance work completed; ongoing security configuration and policy review remain |
| 11.1 | Travel and exploration database foundation | Merged and applied |
| 11.2 | GM journey and stop management | Implemented |
| 11.3 | Route progression and journey lifecycle | Implemented |
| 11.4 | Player discoveries and exploration visibility | Implemented |
| 11.5 | Regional conditions and timeline integration | Implemented |
| 12.1 | Immutable regional condition history and GM audit view | Merged and migrated; live Pages verification pending |
| 12.2 | Atomic session outcomes and linked world consequences | Merged and migrated; live Pages verification pending |

## Technical architecture

- **Frontend:** Static HTML, CSS, and JavaScript hosted on GitHub Pages.
- **Backend:** Supabase Authentication, PostgreSQL, RLS, and Edge Functions.
- **Database project:** Supabase project reference `kirqikufejgffprpzxdc`.
- **Migrations:** Versioned SQL files in `supabase/migrations/`.
- **Regression tests:** Node.js tests in `tests/`.

Campaign-owned data must be scoped by `campaign_id`. RLS is the security boundary; hiding controls in the browser is not sufficient. GM notes and unreleased content must not be returned by player-facing queries. The browser must never contain Supabase secret or service-role credentials.

The `campaign-access` Edge Function source is in `supabase/functions/campaign-access/index.ts`. It validates the authenticated caller's campaign authority before privileged invitation operations.

## Development and deployment

1. Inspect the relevant frontend, database schema, migrations, and RLS policies before changing behavior.
2. Create a focused feature branch from `main`.
3. Preserve existing IDs, ownership, memberships, relationships, and campaign data.
4. Add regression tests for new behavior and permission boundaries.
5. Open a pull request with scope, risk, and validation notes.
6. Merge only after the complete required CI checks pass and the PR head is verified.
7. Apply migrations only after merge, then verify schema, constraints, indexes, and RLS.
8. Verify GitHub Pages deployment and the relevant live behavior before reporting completion.

For schema or RLS changes, document role behavior and test GM, Player, Spectator, non-member, and removed-member access. Prefer additive, reversible migrations. Do not consolidate permissive policies until equivalent access behavior has been demonstrated.

## Known limitations and follow-up

- Some 5e.tools catalog entries are compact option metadata, not full rules text. Builder coverage must not be described as complete automation until applicable rules and prerequisites are implemented and tested.
- Calendar of Harptos is currently supported for Forgotten Realms campaign chronology. Fully campaign-configurable calendar behavior remains a future enhancement.
- Regional state history begins with a baseline snapshot for existing conditions. Changes before Phase 12.1 are not reconstructable; future create, update, and delete operations are captured as immutable GM-only snapshots.
- Phase 12.2 adds one optional world consequence per session outcome in the current GM form; multiple consequences can be recorded as separate outcomes. The database RPC accepts a bounded array and applies all included effects transactionally.
- Supabase advisor warnings about multiple permissive policies require policy-by-policy permission-equivalence review before any consolidation.
- Leaked-password protection was previously identified as disabled. Verify and enable it through Supabase Dashboard → Authentication → Password Security; do not attempt to change it through unsupported SQL or guessed APIs.

## Connect and configure Supabase

The project URL and browser-safe publishable key are prefilled in the application. Supabase publishable keys are intended for browser use when RLS is enabled and correctly configured. Never paste or commit a secret or service-role key.

In Supabase Authentication → URL Configuration, allow the deployed GitHub Pages URL:
`https://jbship2.github.io/emerald-twilight-campaign-portal/`

Enable the intended email sign-in method and verify the invitation Edge Function's redirect configuration when changing the deployment URL.

## Privacy

This repository is public. Do not commit private campaign exports, player personal details, passwords, Supabase secret keys, or service-role keys. Keep campaign-specific content and private GM material in the protected campaign database, not in public source files.
