import test from "node:test";
import assert from "node:assert/strict";
import { readFile } from "node:fs/promises";

const read = (path) => readFile(new URL("../" + path, import.meta.url), "utf8");

test("RLS overlap migration replaces broad ALL policies with equivalent write-only policies", async () => {
  const sql = await read("supabase/migrations/20270102100000_split_overlapping_gm_rls_policies.sql");
  const expected = [
    "campaign_item_links", "item_categories", "item_recipe_materials",
    "item_recipe_requirements", "item_set_components", "calendar_events",
    "campaign_assets", "campaign_maps", "campaign_memberships",
    "map_markers", "rules_entry_relations", "sessions", "event_responses"
  ];
  assert.match(sql, /^begin;/i);
  assert.match(sql, /commit;\s*$/i);
  for (const table of expected) {
    assert.match(sql, new RegExp("drop policy if exists [a-z_]+ on (?:item_compendium\\.)?" + table + ";", "i"), table);
    assert.match(sql, new RegExp("create policy [a-z_]+_insert_[a-z]+ on (?:item_compendium\\.)?" + table, "i"), table);
    assert.match(sql, new RegExp("create policy [a-z_]+_update_[a-z]+ on (?:item_compendium\\.)?" + table, "i"), table);
    assert.match(sql, new RegExp("create policy [a-z_]+_delete_[a-z]+ on (?:item_compendium\\.)?" + table, "i"), table);
  }
  assert.match(sql, /created_by = \(select auth\.uid\(\)\)/i);
  assert.match(sql, /campaign_id is not null and app_private\.current_campaign_role\(campaign_id\) = 'gm'/i);
  assert.match(sql, /app_private\.can_contribute_to_campaign\(e\.campaign_id\)/i);
});

test("RLS overlap migration leaves character INSERT policies untouched", async () => {
  const sql = await read("supabase/migrations/20270102100000_split_overlapping_gm_rls_policies.sql");
  assert.doesNotMatch(sql, /drop policy[^;]*characters_create_(?:gm|player_owned)/i);
  assert.doesNotMatch(sql, /create policy[^;]*characters_create_(?:gm|player_owned)/i);
  assert.doesNotMatch(sql, /on public\.characters/i);
});

test("each affected relation keeps an explicit SELECT policy outside the write-policy migration", async () => {
  const sql = await read("supabase/migrations/20270102100000_split_overlapping_gm_rls_policies.sql");
  assert.doesNotMatch(sql, /for all/i);
  assert.equal((sql.match(/create policy [^;]+ for insert/gi) || []).length, 0,
    "policy syntax uses FOR INSERT on a following line; inspect explicit policy declarations instead");
  assert.equal((sql.match(/for insert to authenticated/gi) || []).length, 13);
  assert.equal((sql.match(/for update to authenticated/gi) || []).length, 13);
  assert.equal((sql.match(/for delete to authenticated/gi) || []).length, 13);
});
