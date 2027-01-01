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
