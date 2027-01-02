import test from "node:test";
import assert from "node:assert/strict";
import {readFile} from "node:fs/promises";

const read=path=>readFile(new URL("../"+path,import.meta.url),"utf8");
const html=await read("index.html");
const migration=await read("supabase/migrations/20270102130000_phase_12_2_session_world_consequences.sql");
const baseSession=await read("supabase/migrations/20261227231700_session_management_preparation.sql");
const historyMigration=await read("supabase/migrations/20270102120000_phase_12_regional_state_history.sql");

test("campaign portal inline module syntax remains valid",()=>{
 const module=html.match(/<script type="module">([\s\S]*?)<\/script>/)?.[1]||"";
 assert.ok(module.length>1000);
 assert.doesNotThrow(()=>new Function(module.replace(/^import[^\n]*\n/m,"")));
});

test("session outcome UI supports faction, regional, discovery, and timeline consequences",()=>{
 for(const kind of ["faction_influence","regional_state","discovery","timeline_event"])assert.ok(html.includes('value="'+kind+'"'),kind);
 assert.match(html,/apply_session_outcome_with_effects/);
 assert.match(html,/session_outcome_effects/);
});

test("consequence details are loaded only for GMs and displayed with the related outcome",()=>{
 assert.match(html,/isGM\(\)\?supabase\.from\("session_outcome_effects"\)/);
 assert.match(html,/sessionOutcomeEffects=results\[22\]\.data\|\|\[\]/);
 assert.match(html,/sessionOutcomeEffects\.filter\(e=>e\.outcome_id===x\.id\)/);
});

test("effect audit table is immutable to clients and readable only by campaign GMs",()=>{
 assert.match(migration,/alter table public\.session_outcome_effects enable row level security/);
 assert.match(migration,/revoke all on table public\.session_outcome_effects from public, anon, authenticated/);
 assert.match(migration,/grant select on public\.session_outcome_effects to authenticated/);
 assert.match(migration,/current_campaign_role\(campaign_id\) = 'gm'/);
});

test("transactional consequence RPC preserves the existing quest and objective outcome workflow",()=>{
 assert.match(baseSession,/create or replace function public\.apply_session_outcome/);
 assert.match(migration,/public\.apply_session_outcome\(/);
 assert.match(migration,/returns uuid[\s\S]*?security definer/);
 assert.match(migration,/current_campaign_role\(p_campaign_id\) is distinct from 'gm'/);
 assert.match(migration,/for v_effect in select value from jsonb_array_elements/);
});

test("faction influence is campaign-validated and clamped to its supported range",()=>{
 assert.match(migration,/select a faction or organization belonging to this campaign/i);
 assert.match(migration,/greatest\(-100,least\(100,fi\.influence_score\+v_delta\)\)/);
});

test("regional consequences validate campaign ownership and severity; existing history trigger captures changes",()=>{
 assert.match(migration,/regional condition does not belong to this campaign/i);
 assert.match(migration,/v_severity < 1 or v_severity > 5/);
 assert.match(migration,/update public\.campaign_regional_states/);
 assert.match(historyMigration,/after insert or update or delete on public\.campaign_regional_states/);
});

test("discovery and timeline effects inherit the session's in-world date",()=>{
 assert.match(migration,/insert into public\.campaign_discoveries/);
 assert.match(migration,/v_session\.world_year,v_session\.world_month,v_session\.world_day,v_session\.world_festival/);
 assert.match(migration,/insert into public\.calendar_events/);
 assert.match(migration,/v_session\.world_time,v_session\.campaign_day_number/);
});

test("all created effects are tied to the outcome and campaign for GM audit",()=>{
 assert.match(migration,/campaign_id,outcome_id,effect_kind,target_id,before_snapshot,after_snapshot,effect_data,created_by/);
 assert.match(migration,/values \(p_campaign_id,v_outcome_id,v_kind,v_target_id,v_before,v_after,v_details,auth\.uid\(\)\)/);
});
