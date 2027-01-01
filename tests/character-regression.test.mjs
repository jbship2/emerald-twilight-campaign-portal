import test from "node:test";
import assert from "node:assert/strict";
import { readFile } from "node:fs/promises";

const read = (path) => readFile(new URL("../" + path, import.meta.url), "utf8");
const source = {};
const creatureSource = await read("creature-compendium.js");
for (const path of ["character-builder.html", "character-sheet.html", "character-equipment.html", "level-up.html", "index.html"]) {
  source[path] = await read(path);
}

function moduleScript(html, file) {
  const match = html.match(/<script type="module">([\s\S]*?)<\/script>/);
  assert.ok(match, file + " must contain a module script");
  return match[1].replace(/^import .*?;\s*/m, "");
}

test("character page module scripts remain syntactically valid", () => {
  for (const [file, html] of Object.entries(source)) {
    assert.doesNotThrow(() => new Function(moduleScript(html, file)), file + " module syntax");
  }
});

test("character export uses the browser URL object API", () => {
  assert.match(source["character-builder.html"], /window\.URL\.createObjectURL\(blob\)/);
  assert.match(source["character-builder.html"], /window\.URL\.revokeObjectURL\(url\)/);
});

test("character import preserves the complete exported sheet payload", () => {
  const html = source["character-builder.html"];
  assert.match(html, /structuredClone\(bundle\.sheet_data\)/);
  assert.match(html, /loadedSheetData=importedSheetData/);
  assert.match(html, /\.\.\.loadedSheetData,schema_version/);
  assert.match(html, /hit_points:!character&&loadedSheetData\.hit_points/);
});

test("player character lists filter by the signed-in owner", () => {
  assert.match(source["character-builder.html"], /eq\("owner_user_id",user\.id\)/);
  assert.match(source["index.html"], /c\.owner_user_id===user\.id/);
});

test("character sheet saves use optimistic concurrency", () => {
  const html = source["character-sheet.html"];
  assert.match(html, /select\("sheet_data,updated_at"\)/);
  assert.match(html, /loadedSheetUpdatedAt=s\.data\?\.updated_at/);
  assert.match(html, /query\.eq\("updated_at",loadedSheetUpdatedAt\)/);
  assert.match(html, /This character sheet was changed in another session/);
});

test("player creation uses the atomic RPC and GM creation cleans up failed sheet writes", () => {
  const html = source["character-builder.html"];
  assert.match(html, /db\.rpc\("create_player_character"/);
  assert.match(html, /if\(!playerRpcCreated\)/);
  assert.match(html, /if\(createdNow\)\{const cleanup=await db\.from\("characters"\)\.delete\(\)/);
});

test("level-up uses sheet-version and character-level compare-and-swap guards", () => {
  const html = source["level-up.html"];
  assert.match(html, /select\("sheet_data,updated_at"\)/);
  assert.match(html, /sheetUpdate\.eq\("updated_at",latestSheet\.updated_at\)/);
  assert.match(html, /eq\("level",oldLevel\)\.select\("id"\)\.maybeSingle\(\)/);
  assert.match(html, /eq\("updated_at",savedAt\)/);
  assert.match(html, /No advancement was applied/);
});

test("equipment and character sheet pages retain campaign-scoped access queries", () => {
  for (const file of ["character-sheet.html", "character-equipment.html"]) {
    assert.match(source[file], /eq\("campaign_id",campaignId\)/, file + " campaign scope");
  }
});


test("encounter combatant HP, AC, and quantity are validated before persistence", () => {
  const js = creatureSource;
  assert.match(js, /function validateCombatStats\(hp,max,ac\)/);
  assert.match(js, /Current HP cannot exceed maximum HP/);
  assert.match(js, /Quantity must be a whole number from 1 to 1000/);
  assert.match(js, /validateCombatStats\(hp,(?:maximum|max),ac\)/);
  const creatureAdd = js.slice(js.indexOf("async function addRoster"), js.indexOf("async function addManualRoster"));
  assert.match(creatureAdd, /validateCombatStats\(maximum,maximum,ac\)/);
  assert.match(creatureAdd, /if\(!Number\.isInteger\(quantity\)\|\|quantity<1\|\|quantity>1000\)/);
  assert.match(creatureAdd, /const dexMod=Math\.floor\(\(dex-10\)\/2\)/);
  assert.match(creatureAdd, /Math\.floor\(Math\.random\(\)\*20\)\+1\+dexMod/);
  assert.match(creatureAdd, /quantity:1,initiative:/);
  assert.match(creatureAdd, /sort_order:sort\+i/);
  assert.match(creatureAdd, /Array\.from\(\{length:quantity\}/);
});

test("creature quantities create individual combatants with independently rolled initiative and HP state", () => {
  const js = creatureSource;
  const add = js.slice(js.indexOf("async function addRoster"), js.indexOf("async function addManualRoster"));
  assert.match(add, /Array\.from\(\{length:quantity\}/);
  assert.match(add, /quantity:1/);
  assert.match(add, /display_name:quantity===1\?baseName:baseName\+" "\+\(i\+1\)/);
  assert.match(add, /initiative:Math\.floor\(Math\.random\(\)\*20\)\+1\+dexMod/);
  assert.match(add, /current_hp:maximum,maximum_hp:maximum/);
  assert.match(js, /async function saveInitiative\(e\)/);
  assert.match(js, /\.update\(\{initiative\}\)/);
});

test("active combat presents the current turn, round, next-turn and end-combat controls", () => {
  const js = creatureSource;
  assert.match(js, /class="combat-tracker"/);
  assert.match(js, /data-next=/);
  assert.match(js, /data-next-status="complete"/);
  assert.match(js, /is-active-turn/);
  assert.match(js, /data-start=/);
  assert.match(js, /function nextCombatSlot\(e\)/);
  assert.match(js, /function livingCombatOrder\(id\)/);
});

test("manual participants receive individual initiative rolls using Dexterity modifier", () => {
  const add = creatureSource.slice(creatureSource.indexOf("async function addManualRoster"), creatureSource.indexOf("async function saveInitiative"));
  assert.match(add, /dex_mod/);
  assert.match(add, /Math\.floor\(Math\.random\(\)\*20\)\+1\+dexMod/);
  assert.match(add, /quantity:1,initiative:/);
  assert.match(add, /sort_order:sort\+i/);
  assert.match(add, /individual initiative rolls/);
});

test("initiative can be edited after its automatic roll", () => {
  assert.match(creatureSource, /async function saveInitiative\(e\)/);
  assert.match(creatureSource, /\.update\(\{initiative\}\)/);
  assert.match(creatureSource, /class="initiative-form"/);
});

test("shared dark-module contrast stylesheet defines accessible muted text and focus states", async () => {
  const css = await read("ui-enhancements.css");
  assert.match(css, /body:has\(\.layout\).*color:#c4d0c5/);
  assert.match(css, /outline:2px solid #f0d99f/);
  assert.match(css, /::placeholder\{color:#b8c4b8;opacity:1\}/);
});

test("creature module remains syntactically valid", () => {
  const js = creatureSource.replace(/^import .*?;\s*/m, "");
  assert.doesNotThrow(() => new Function(js), "creature-compendium.js module syntax");
});

test("creature module search and filter selectors match the page controls", () => {
  const js = creatureSource;
  assert.match(js, /\$\("#creature-search"\)\.oninput=renderProfiles/);
  assert.match(js, /\$\("#creature-filter"\)\.onchange=renderProfiles/);
});

test("encounter lifecycle controls only expose valid start and next-turn actions", () => {
  const js = creatureSource;
  assert.match(js, /encounter\.status!==\"planned\"/);
  assert.match(js, /e\.status!==\"active\"/);
  assert.match(js, /e\.status===\"planned\"/);
  assert.match(js, /e\.status===\"active\"/);
  assert.match(js, /await updateEncounter\(id,\{current_round:slot\.round,active_sort_order:slot\.row\.sort_order\}\)/);
});

test("initiative progression skips defeated combatants without losing round order", () => {
  const js = creatureSource;
  assert.match(js, /function livingCombatOrder\(id\)/);
  assert.match(js, /function nextCombatSlot\(e\)/);
  assert.match(js, /const currentIndex=ordered\.findIndex\(x=>x\.sort_order===e\.active_sort_order\)/);
  assert.match(js, /const next=living\.find\(x=>ordered\.indexOf\(x\)>currentIndex\)/);
  assert.match(js, /return next\?\{row:next,round:Math\.max\(1,round\)\}:\{row:living\[0\],round:Math\.max\(1,round\)\+1\}/);
  assert.match(js, /active_sort_order:slot\.row\.sort_order/);
  assert.match(js, /armor_class:ac,stat_snapshot:snap/);
});


test("encounter status transitions reject invalid reopening and clear the active slot on exit", () => {
  const js = creatureSource;
  assert.match(js, /async function transitionEncounterStatus\(id,next\)/);
  assert.match(js, /encounter\.status===\"planned\"&&next===\"cancelled\"/);
  assert.match(js, /encounter\.status===\"active\"&&\(next===\"complete\"\|\|next===\"cancelled\"\)/);
  assert.match(js, /await updateEncounter\(id,\{status:next,active_sort_order:null\}\)/);
  assert.match(js, /transitionEncounterStatus\(x\.dataset\.encStatus,x\.value\)/);
});


test("parchment cards and green disclosure headers retain contrasting text palettes", async () => {
  const css = await read("ui-enhancements.css");
  assert.match(css, /\.encounter-panel\)\{\s*color:#241b12!important/);
  assert.match(css, /details\.panel,details\.ui-accordion,\.encounter-panel\)>summary/);
  assert.match(css, /color:#fff1c8!important/);
  assert.match(css, /combat-kicker\{color:#f0d99f!important\}/);
  assert.match(css, /\.encounter-panel \.combatant-row :is\(p,span,strong,label,small,b\)\{color:#f3f1e7!important\}/);
});
