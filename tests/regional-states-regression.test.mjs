import test from "node:test";
import assert from "node:assert/strict";
import {readFile} from "node:fs/promises";
const read=p=>readFile(new URL("../"+p,import.meta.url),"utf8");
const js=await read("regional-states.js"),html=await read("regional-states.html"),nav=await read("site-navigation.js"),home=await read("index.html");
test("regional states module syntax is valid",()=>assert.doesNotThrow(()=>new Function(js.substring(js.indexOf(";")+1))));
test("regional state reads and writes are scoped to the active campaign",()=>{assert.match(js,/eq\("campaign_id",S\.campaign\.id\)/);assert.match(js,/campaign_id:S\.campaign\.id/);});
test("regional state player view filters to released member and public records",()=>assert.match(js,/S\.states\.filter\(x=>gm\(\)\|\|\["members","public"\]\.includes\(x\.visibility\)\)/));
test("regional state mutations are GM-gated and rely on existing database RLS",()=>{assert.match(js,/if\(!gm\(\)\)return/);assert.match(js,/created_by=S\.user\.id/);assert.match(js,/updated_by:S\.user\.id/);});
test("regional state editor supports categories, severity, active status, linked location and Harptos date",()=>{for(const f of ["state_key","state_category","severity","active","world_page_id","world_year","world_month","world_day","world_festival","visibility"])assert.ok(js.includes(f),f);});
test("regional states module is linked from shared navigation",()=>{assert.match(nav,/regional-states\.html/);assert.match(html,/regional-states\.js/);});
test("campaign timeline loads RLS-filtered regional conditions from the active campaign",()=>{assert.match(home,/from\("campaign_regional_states"\)/);assert.match(home,/\.eq\("campaign_id",id\)/);assert.match(home,/regionalStates=regionalResult\.data\|\|\[\]/);});
test("campaign timeline sorts regional conditions alongside events and sessions by Harptos date",()=>{assert.match(home,/const regionalRows=regionalStates\.map/);assert.match(home,/\.\.\.regionalRows/);assert.match(home,/worldDateSort\(a\.world\)-worldDateSort\(b\.world\)/);assert.match(home,/Regional condition/);});

test("regional state history migration captures baseline, create, update, and delete snapshots",async()=>{const migration=await read("supabase/migrations/20270102120000_phase_12_regional_state_history.sql");for(const action of ["baseline","created","updated","deleted"])assert.ok(migration.includes("'"+action+"'"));assert.match(migration,/after insert or update or delete on public\.campaign_regional_states/);assert.match(migration,/to_jsonb\(new\)/);assert.match(migration,/to_jsonb\(old\)/);});
test("regional state history is immutable to clients and GM-only to read",async()=>{const migration=await read("supabase/migrations/20270102120000_phase_12_regional_state_history.sql");assert.match(migration,/enable row level security/);assert.match(migration,/grant select on public\.campaign_regional_state_history to authenticated/);assert.match(migration,/revoke insert, update, delete, truncate, references, trigger/);assert.match(migration,/current_campaign_role\(campaign_id\) = 'gm'/);});
test("regional state page loads and displays history only for GMs",()=>{assert.match(js,/gm\(\)\?db\.from\("campaign_regional_state_history"\)/);assert.match(js,/S\.history=h\.data\|\|\[\]/);assert.match(js,/Regional change history/);assert.match(js,/Immutable GM-only snapshots/);});
