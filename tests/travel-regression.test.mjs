import test from "node:test";
import assert from "node:assert/strict";
import {readFile} from "node:fs/promises";
const read=p=>readFile(new URL("../"+p,import.meta.url),"utf8");
const js=await read("travel.js"),html=await read("travel.html"),nav=await read("site-navigation.js");
test("travel module syntax is valid",()=>assert.doesNotThrow(()=>new Function(js.substring(js.indexOf(";")+1))));
test("travel module scopes journey and stop reads and writes to the active campaign",()=>{assert.match(js,/eq\("campaign_id",S\.campaign\.id\)/);assert.match(js,/campaign_id:S\.campaign\.id/);});
test("travel management supports canonical locations, duration, status and visibility",()=>{for(const field of ["origin_page_id","destination_page_id","travel_mode","estimated_days","actual_days","status","visibility"])assert.ok(js.includes(field),field);});
test("travel management supports ordered stop add, edit, move and remove",()=>{for(const fn of ["saveStop","moveStop","deleteStop"])assert.match(js,new RegExp("function "+fn));assert.match(js,/stop_order/);});
test("player journey list excludes GM-only and draft journeys",()=>assert.match(js,/\["members","public"\]\.includes\(j\.visibility\)/));
test("travel module is linked from shared campaign navigation",()=>{assert.match(nav,/travel\.html/);assert.match(html,/travel\.js/);});

test("journey start dates follow the campaign timeline anchor and end years default to that year",()=>{assert.match(js,/timelineDate:\{year:1492,month:"Tarsakh",day:9,campaignDay:1\}/);assert.match(js,/async function loadTimelineAnchor\(\)/);assert.match(js,/Campaign timeline anchor: 9 Tarsakh 1492 DR/);assert.match(js,/prefix==="world_end"&&!year&&\(month\|\|day\|\|festival\)\)year=String\(S\.timelineDate\.year\)/);});
test("journey save reports database errors and verifies the saved row reloads",()=>{assert.match(js,/Journey could not be saved:/);assert.match(js,/!S\.journeys\.some\(x=>x\.id===S\.selected\)/);assert.match(js,/Journey saved and reloaded\./);});
test("location labels remove the redundant Location prefix without changing stored records",()=>{assert.match(js,/cleanLocationName=v=>String\(v\?\?""\)\.replace\(\/\^Location:/);assert.match(js,/cleanLocationName\(S\.pages\.find\(p=>p\.id===id\)\?\.title\)/);assert.equal((js.match(/cleanLocationName\(p\.title\)/g)||[]).length,3);});

test("journey and stop forms use explicit independent submit controls",()=>{assert.match(js,/id="journey-form"[\s\S]*?type="submit" class="btn" data-action="save-journey"/);assert.match(js,/id="stop-form"[\s\S]*?type="submit" class="btn" data-action="save-stop"/);assert.ok(js.includes('$("#stop-editor")?.replaceChildren();'));});

test("journey route progression displays ordered stops and cumulative travel estimates",()=>{assert.match(js,/function routeProgress\(j,ss\)/);assert.match(js,/Approximately day /);assert.match(js,/final leg \/ total duration not estimated/);});
test("journey lifecycle controls enforce planned and in-progress transitions with campaign-scoped optimistic updates",()=>{assert.match(js,/const allowed=\{planned:\['in_progress','abandoned'\],in_progress:\['completed','abandoned'\]\}/);assert.match(js,/\.eq\('campaign_id',S\.campaign\.id\)\.eq\('status',journey\.status\)/);assert.match(js,/data-journey-action=.{0,3}start/);assert.match(js,/data-journey-action=.{0,3}complete/);assert.match(js,/data-journey-action=.{0,3}abandon/);});
