import test from "node:test";
import assert from "node:assert/strict";
import { readFile } from "node:fs/promises";

const read = (path) => readFile(new URL("../" + path, import.meta.url), "utf8");
const treeFiles = ["campaign-import.html","character-builder.html","character-equipment.html","character-sheet.html","creature-compendium.html","creature-compendium.js","homebrew.html","homebrew.js","index.html","item-compendium.html","item-compendium.js","level-up.html","rules-compendium.html","rules-compendium.js","site-navigation.js","world-events.html","world-events.js"];
const browserSources = await Promise.all(treeFiles.map(async (path) => ({ path, content: await read(path) })));

test("browser-delivered source never contains a Supabase service-role or secret key", () => {
  for (const { path, content } of browserSources) {
    assert.doesNotMatch(content, /SUPABASE_(?:SERVICE_ROLE|SECRET)_KEY/i, path);
    assert.doesNotMatch(content, /service_role\s*[:=]/i, path);
  }
});

test("browser-delivered source contains no dynamic code execution primitives", () => {
  for (const { path, content } of browserSources) {
    assert.doesNotMatch(content, /\beval\s*\(/, path);
    assert.doesNotMatch(content, /new\s+Function\s*\(/, path);
  }
});

test("all external links opened in a new tab protect the opener context", () => {
  for (const { path, content } of browserSources) {
    const links = content.match(/<a\b[^>]*target=["']_blank["'][^>]*>/gi) || [];
    for (const link of links) {
      assert.match(link, /rel=["'][^"']*\b(?:noopener|noreferrer)\b/i, path + ": " + link);
    }
  }
});

test("player character creation RPC executes with caller privileges and is not public", async () => {
  const sql = await read("supabase/migrations/20261228005500_make_player_character_rpc_invoker.sql");
  assert.match(sql, /security invoker/i);
  assert.match(sql, /revoke all on function public\.create_player_character[\s\S]*from public, anon/i);
  assert.match(sql, /grant execute on function public\.create_player_character[\s\S]*to authenticated/i);
  assert.match(sql, /auth\.uid\(\)/);
});

test("campaign access edge function verifies caller identity and GM authority before admin writes", async () => {
  const source = await read("supabase/functions/campaign-access/index.ts");
  assert.match(source, /callerClient\.auth\.getUser\(\)/);
  assert.match(source, /if\s*\(\s*!callerIsGM\s*\) return json/);
  assert.match(source, /const admin = createClient/);
  assert.match(source, /if \(action === "set_password"\)/);
  assert.match(source, /if \(action !== "invite" && action !== "set_password"\)/);
  assert.match(source, /allowedOrigins\.has\(origin\)/);
});

test("character delete RLS policy keeps GM/owner checks and evaluates auth.uid once per statement", async () => {
  const sql = await read("supabase/migrations/20270101170000_optimize_character_delete_rls_identity_check.sql");
  assert.match(sql, /create policy characters_delete_gm_or_owner/i);
  assert.match(sql, /current_campaign_role\(campaign_id\) = 'gm'/i);
  assert.match(sql, /owner_user_id = \(select auth\.uid\(\)\)/i);
  assert.match(sql, /kind = 'player_character'/i);
  assert.match(sql, /can_contribute_to_campaign\(campaign_id\)/i);
});

test("high-impact foreign-key index migration covers the largest mutable portal tables", async () => {
  const sql = await read("supabase/migrations/20270101173000_index_high_impact_foreign_keys.sql");
  for (const index of [
    "campaign_items_category_id_idx", "campaign_items_created_by_idx", "campaign_items_updated_by_idx",
    "item_import_staging_reviewed_by_idx", "item_import_staging_created_by_idx",
    "world_pages_updated_by_idx", "world_pages_created_by_idx",
    "characters_owner_user_id_idx", "characters_world_page_id_idx", "characters_created_by_idx",
    "character_sheets_updated_by_idx"
  ]) assert.match(sql, new RegExp("create index if not exists " + index, "i"));
});

test("Phase 11 travel and exploration schema enforces campaign scope, visibility, and Harptos dates", async () => {
  const sql = await read("supabase/migrations/20270101200000_phase_11_travel_exploration_foundation.sql");
  for (const table of ["campaign_travel_journeys", "campaign_travel_stops", "campaign_discoveries", "campaign_regional_states"]) {
    assert.ok(sql.toLowerCase().includes("create table public." + table));
    assert.ok(sql.toLowerCase().includes("alter table public." + table + " enable row level security"));
  }
  for (const policy of ["travel_journeys_read_visibility", "travel_stops_read_visibility", "discoveries_read_visibility", "regional_states_read_visibility"]) {
    assert.ok(sql.includes(policy));
  }
  assert.ok(sql.includes("world_start_year"));
  assert.ok(sql.includes("world_start_festival"));
  assert.ok(sql.includes("campaign_travel_stops_journey_campaign_fk"));
  assert.ok(sql.includes("campaign_discoveries_journey_campaign_fk"));
  assert.ok(sql.includes("current_campaign_role(campaign_id)='gm'"));
});
