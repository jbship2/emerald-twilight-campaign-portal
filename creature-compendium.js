import { createClient } from "https://esm.sh/@supabase/supabase-js@2.112.3";
const url=localStorage.getItem("campaign-portal-project-url")||"https://kirqikufejgffprpzxdc.supabase.co";
const key=localStorage.getItem("campaign-portal-publishable-key")||"sb_publishable_Wk6eYBtkMLSKcP-ZWRUCug_4Gz-os3r";
const supabase=createClient(url,key,{auth:{persistSession:true,autoRefreshToken:true,detectSessionInUrl:true}});
const db=supabase.schema("creature_compendium"),$=s=>document.querySelector(s);
const esc=v=>String(v??"").replace(/[&<>"']/g,c=>({"&":"&amp;","<":"&lt;",">":"&gt;",'"':"&quot;","'":"&#39;"}[c]));
const S={user:null,campaigns:[],campaign:null,role:"",profiles:[],mods:[],links:[],pages:[],sessions:[],encounters:[],roster:[],gm:[],msg:"",kind:""};
function say(m,k=""){S.msg=m;S.kind=k;render();}
function gm(){return S.role==="gm";}
function parse(form,name,wantArray=false){let v;try{v=JSON.parse(String(new FormData(form).get(name)||""));}catch{throw new Error(name.replaceAll("_"," ")+" must be valid JSON.");}if(!v||typeof v!=="object"||Array.isArray(v)!==wantArray)throw new Error(name.replaceAll("_"," ")+(wantArray?" must be a JSON array.":" must be a JSON object."));return v;}
function nval(v){if(String(v??"").trim()==="")return null;const n=Number(v);if(!Number.isFinite(n))throw new Error("Enter valid numeric stats.");return n;}
const names=["size","creature_type","alignment","challenge_rating","experience_points","armor_class","hit_points","hit_dice","senses","languages","source_name","source_reference","edition","notes"];
function selectOptions(rows,placeholder,fn){return '<option value="">'+esc(placeholder)+'</option>'+rows.map(fn).join("");}
function profileLabel(p){return p.name+(p.profile_kind==="variant"?" · variant":"");}
function refreshOptions(){
 const bases=S.profiles.filter(p=>p.profile_kind==="base"&&!p.archived);
 $("#base-profile").innerHTML=selectOptions(bases,"Choose base creature",p=>'<option value="'+esc(p.id)+'">'+esc(p.name)+'</option>');
 $("#quest-creature").innerHTML=selectOptions(S.profiles.filter(p=>!p.archived),"Choose creature",p=>'<option value="'+esc(p.id)+'">'+esc(profileLabel(p))+'</option>');
 const pageOpts=selectOptions(S.pages,"Choose campaign record",p=>'<option value="'+esc(p.id)+'">'+esc(p.title)+' · '+esc(p.page_type||"record")+'</option>');
 $("#quest-page").innerHTML=pageOpts;$("#encounter-page").innerHTML=pageOpts;
 $("#encounter-session").innerHTML=selectOptions(S.sessions,"No linked session",x=>'<option value="'+esc(x.id)+'">'+esc(x.title)+'</option>');
}
function statsText(p){return JSON.stringify({size:p.size,type:p.creature_type,alignment:p.alignment,challenge_rating:p.challenge_rating,experience_points:p.experience_points,armor_class:p.armor_class,hit_points:p.hit_points,hit_dice:p.hit_dice,speed:p.speed,ability_scores:p.ability_scores,saving_throws:p.saving_throws,skills:p.skills,defenses:p.defenses,senses:p.senses,languages:p.languages,traits:p.traits,actions:p.actions,reactions:p.reactions,legendary_actions:p.legendary_actions},null,2);}
function renderProfiles(){
 const q=$("#search").value.trim().toLowerCase(),kind=$("#filter").value;
 const rows=S.profiles.filter(p=>!p.archived&&(kind==="all"||p.profile_kind===kind)&&(!q||[p.name,p.creature_type,p.challenge_rating,p.source_name,p.source_reference].join(" ").toLowerCase().includes(q))).sort((a,b)=>a.name.localeCompare(b.name));
 $("#profile-count").textContent=rows.length+" profiles";
 $("#profiles").innerHTML=rows.length?rows.map(p=>{
  const ms=S.mods.filter(m=>m.profile_id===p.id),qs=S.links.filter(l=>l.creature_id===p.id),base=S.profiles.find(x=>x.id===p.base_profile_id);
  return '<details class="card"><summary><strong>'+esc(p.name)+'</strong><span class="muted"> · '+esc([p.profile_kind,p.size,p.creature_type,p.challenge_rating?"CR "+p.challenge_rating:""].filter(Boolean).join(" · "))+'</span></summary><p class="statline">'+(p.armor_class!==null?"AC "+p.armor_class:"")+(p.hit_points!==null?" · HP "+p.hit_points:"")+(p.alignment?" · "+esc(p.alignment):"")+'</p>'+(base?'<p class="small muted">Variant of '+esc(base.name)+'</p>':"")+(p.source_name||p.source_reference?'<p class="small muted">Source: '+esc([p.source_name,p.source_reference,p.edition].filter(Boolean).join(" · "))+'</p>':"")+(p.notes?'<p>'+esc(p.notes)+'</p>':"")+'<details class="nested"><summary>Full stat block</summary><pre>'+esc(statsText(p))+'</pre></details>'+'<details class="nested"><summary>Modifications · '+ms.length+'</summary>'+ms.map(m=>'<div class="row-card row"><div><strong>'+esc(m.label)+'</strong><p>'+esc(m.notes)+'</p><pre>'+esc(JSON.stringify(m.changes,null,2))+'</pre></div>'+(gm()?'<button class="btn danger" data-mod-del="'+esc(m.id)+'">Remove</button>':"")+'</div>').join("")+(gm()?'<form class="mod-form" data-profile="'+esc(p.id)+'"><div class="grid"><label class="field">Modification name<input name="label" required></label><label class="field">Notes<input name="notes"></label></div><label class="field">Changes (JSON object)<textarea name="changes">{}</textarea></label><button class="btn">Add modification</button></form>':"")+'</details>'+(qs.length?'<details class="nested"><summary>Quest links · '+qs.length+'</summary>'+qs.map(l=>'<div class="row-card">'+esc(S.pages.find(x=>x.id===l.world_page_id)?.title||"Campaign record")+' · '+esc(l.relationship.replaceAll("_"," "))+(gm()?'<button class="btn danger" data-link-del="'+esc(l.id)+'">Remove</button>':"")+'</div>').join("")+'</details>':"")+(gm()?'<div class="actions"><button class="btn secondary" data-edit="'+esc(p.id)+'">Edit</button><button class="btn secondary" data-variant="'+esc(p.id)+'">Create variant</button><button class="btn secondary" data-archive="'+esc(p.id)+'">Archive</button></div>':"")+'</details>';
 }).join(""):'<div class="empty">No matching creature profiles. GMs can add creatures above.</div>';
}
function hpStatus(h,m){if(h===null||m===null||m<=0)return "unknown";let r=h/m;return r<=0?"defeated":r<=.25?"critical":r<=.5?"bloodied":r<1?"wounded":"unharmed";}
function roster(encId){return S.roster.filter(x=>x.encounter_id===encId);}
function gmState(id){return S.gm.find(x=>x.encounter_creature_id===id);}
function combatOrder(id){return roster(id).slice().sort((a,b)=>(Number(b.initiative??-999)-Number(a.initiative??-999))||a.sort_order-b.sort_order);}
function renderEncounters(){
 $("#encounter-count").textContent=S.encounters.length+" visible";
 $("#encounters").innerHTML=S.encounters.length?S.encounters.map(e=>{
  const rows=roster(e.id),ordered=combatOrder(e.id),active=ordered.find(x=>x.sort_order===e.active_sort_order);
  const rosterHtml=ordered.length?ordered.map(r=>{
   const gs=gmState(r.id),turn=e.status==="active"&&active?.id===r.id;
   return '<article class="row-card"><div class="row"><div><strong>'+esc(r.display_name)+'</strong> '+(r.quantity>1?"×"+r.quantity:"")+(turn?" · TURN":"")+'<div class="small muted">'+(r.initiative===null?"No initiative":"Init "+r.initiative)+' · '+esc(r.public_hp_status.replaceAll("_"," "))+(r.public_conditions?" · "+esc(r.public_conditions):"")+'</div></div>'+(gm()?'<div class="actions"><button class="btn secondary" data-visible="'+esc(r.id)+'">'+(r.visible_to_players?"Hide":"Reveal")+'</button><button class="btn danger" data-roster-del="'+esc(r.id)+'">Remove</button></div>':"")+'</div>'+(gm()?'<details class="nested"><summary>Private stats & HP'+(gs?.current_hp!==null&&gs?.current_hp!==undefined?" · "+gs.current_hp+"/"+gs.maximum_hp:"")+'</summary><form class="state-form" data-roster="'+esc(r.id)+'"><div class="grid"><label class="field">Current HP<input name="hp" type="number" min="0" value="'+esc(gs?.current_hp??"")+'"></label><label class="field">Maximum HP<input name="max" type="number" min="0" value="'+esc(gs?.maximum_hp??"")+'"></label><label class="field">Armor class<input name="ac" type="number" min="0" value="'+esc(gs?.armor_class??"")+'"></label><label class="field">Visible condition<input name="conditions" value="'+esc(r.public_conditions)+'"></label></div><label class="field">GM notes<textarea name="notes">'+esc(gs?.gm_notes||"")+'</textarea></label><details class="nested"><summary>Stat snapshot</summary><pre>'+esc(JSON.stringify(gs?.stat_snapshot||{},null,2))+'</pre></details><button class="btn">Save combat state</button></form></details>':"")+'</article>';
  }).join(""):'<div class="empty">No creatures added.</div>';
  return '<details class="panel"><summary>'+esc(e.title)+' · '+esc(e.status)+' · '+esc(e.visibility)+' · '+rows.length+' creature entries</summary><p class="small muted">'+esc([e.location,S.pages.find(x=>x.id===e.world_page_id)?.title,S.sessions.find(x=>x.id===e.session_id)?.title].filter(Boolean).join(" · "))+'</p><div class="row"><span class="badge">Round '+e.current_round+'</span>'+(gm()?'<div class="actions"><select data-enc-status="'+esc(e.id)+'"><option value="planned" '+(e.status==="planned"?"selected":"")+'>Planned</option><option value="active" '+(e.status==="active"?"selected":"")+'>Active</option><option value="complete" '+(e.status==="complete"?"selected":"")+'>Complete</option><option value="cancelled" '+(e.status==="cancelled"?"selected":"")+'>Cancelled</option></select><button class="btn secondary" data-start="'+esc(e.id)+'">Start combat</button><button class="btn" data-next="'+esc(e.id)+'">Next turn</button></div>':"")+'</div>'+rosterHtml+(gm()?'<details class="nested"><summary>Add creature</summary><form class="roster-form" data-encounter="'+esc(e.id)+'"><div class="grid"><label class="field">Creature<select name="profile" required>'+S.profiles.filter(p=>!p.archived).map(p=>'<option value="'+esc(p.id)+'">'+esc(p.name+(p.profile_kind==="variant"?" · variant":""))+'</option>').join("")+'</select></label><label class="field">Modification<select name="mod"><option value="">None</option>'+S.mods.map(m=>'<option value="'+esc(m.id)+'">'+esc(m.label)+'</option>').join("")+'</select></label><label class="field">Name override<input name="display"></label><label class="field">Quantity<input name="quantity" type="number" min="1" max="1000" value="1"></label><label class="field">Initiative<input name="initiative" type="number" step=".01"></label><label class="field">Player view<select name="visible"><option value="false">Hidden</option><option value="true">Revealed</option></select></label></div><button class="btn">Add to encounter</button></form></details>':"")+'</details>';
 }).join(""):'<div class="empty">No visible encounters yet.</div>';
}
function render(){
 $("#status").innerHTML=S.msg?'<div class="notice '+(S.kind==="error"?"error":S.kind==="success"?"success":"")+'">'+esc(S.msg)+'</div>':"";
 if(!S.campaign)return;$("#app").classList.remove("hidden");$("#gm-area").classList.toggle("hidden",!gm());$("#quest-panel").classList.toggle("hidden",!gm());$("#encounter-create-area").classList.toggle("hidden",!gm());
 refreshOptions();renderProfiles();
 $("#quest-links").innerHTML=gm()?(S.links.length?S.links.map(l=>'<div class="row-card row">'+esc(S.profiles.find(p=>p.id===l.creature_id)?.name||"Creature")+' · '+esc(S.pages.find(p=>p.id===l.world_page_id)?.title||"Record")+' · '+esc(l.relationship.replaceAll("_"," "))+'<button class="btn danger" data-link-del="'+esc(l.id)+'">Remove</button></div>').join(""):'<p class="muted small">No quest assignments.</p>'):'<p class="muted small">Creature quest assignments are GM-only.</p>';
 renderEncounters();bind();
}
async function load(){
 const m=await supabase.from("campaign_memberships").select("role,status").eq("campaign_id",S.campaign.id).eq("user_id",S.user.id).maybeSingle();
 S.role=S.campaign.owner_id===S.user.id?"gm":(m.data?.status==="active"?m.data.role:"");
 if(!S.role){say("This account does not have active campaign access.","error");return;}
 const rs=await Promise.all([
 db.from("creature_profiles").select("*").eq("campaign_id",S.campaign.id).order("name"),
 db.from("creature_profile_modifications").select("*").eq("campaign_id",S.campaign.id).order("sort_order"),
 db.from("creature_quest_links").select("*").eq("campaign_id",S.campaign.id),
 supabase.from("world_pages").select("id,title,page_type").eq("campaign_id",S.campaign.id).order("title"),
 supabase.from("sessions").select("id,title,session_number").eq("campaign_id",S.campaign.id).order("scheduled_at",{ascending:false}).limit(100),
 db.from("encounters").select("*").eq("campaign_id",S.campaign.id).order("created_at",{ascending:false})
 ]);
 if(rs[0].error){say("Creature storage is unavailable; the schema may need to be applied and added to Supabase Data API exposed schemas. "+rs[0].error.message,"error");$("#app").classList.add("hidden");return;}
 if(rs[5].error){say("Could not load encounters: "+rs[5].error.message,"error");return;}
 [S.profiles,S.mods,S.links,S.pages,S.sessions,S.encounters]=rs.map(x=>x.data||[]);
 if(S.encounters.length){const ids=S.encounters.map(e=>e.id),[r,g]=await Promise.all([db.from("encounter_creatures").select("*").eq("campaign_id",S.campaign.id).in("encounter_id",ids).order("sort_order"),db.from("encounter_creature_gm_state").select("*").eq("campaign_id",S.campaign.id)]);if(r.error){say("Could not load combat roster: "+r.error.message,"error");return;}S.roster=r.data||[];S.gm=g.data||[];}else{S.roster=[];S.gm=[];}
 S.msg="";S.kind="";render();
}
function fillForm(p,variantBase){
 const f=$("#profile-form");f.reset();f.elements.namedItem("profile_id").value=p?.id||"";
 const v={...(p||{})};for(const name of names){const el=f.elements.namedItem(name);if(el)el.value=v[name]??"";}
 for(const name of ["speed","ability_scores","defenses"])f.elements.namedItem(name).value=JSON.stringify(v[name]||{},null,2);
 for(const name of ["saving_throws","skills","traits","actions","reactions","legendary_actions"])f.elements.namedItem(name).value=JSON.stringify(v[name]||[],null,2);
 f.elements.namedItem("profile_kind").value=variantBase?"variant":(p?.profile_kind||"base");
 f.elements.namedItem("base_profile_id").value=variantBase||p?.base_profile_id||"";
 f.elements.namedItem("visibility").value=p?.visibility||"gm";f.closest("details").open=true;f.scrollIntoView({behavior:"smooth",block:"start"});
}
function bind(){
 $("#profile-form").onsubmit=async e=>{e.preventDefault();if(!gm())return;try{const f=e.currentTarget,d=new FormData(f),id=String(d.get("profile_id")||""),v={campaign_id:S.campaign.id,profile_kind:String(d.get("profile_kind")),base_profile_id:String(d.get("base_profile_id")||"")||null,name:String(d.get("name")||"").trim(),size:String(d.get("size")||""),creature_type:String(d.get("creature_type")||""),alignment:String(d.get("alignment")||""),challenge_rating:String(d.get("challenge_rating")||""),experience_points:nval(d.get("experience_points")),armor_class:nval(d.get("armor_class")),hit_points:nval(d.get("hit_points")),hit_dice:String(d.get("hit_dice")||""),speed:parse(f,"speed"),ability_scores:parse(f,"ability_scores"),saving_throws:parse(f,"saving_throws",true),skills:parse(f,"skills",true),defenses:parse(f,"defenses"),senses:String(d.get("senses")||""),languages:String(d.get("languages")||""),traits:parse(f,"traits",true),actions:parse(f,"actions",true),reactions:parse(f,"reactions",true),legendary_actions:parse(f,"legendary_actions",true),source_name:String(d.get("source_name")||""),source_reference:String(d.get("source_reference")||""),edition:String(d.get("edition")||""),notes:String(d.get("notes")||""),visibility:String(d.get("visibility")||"gm"),created_by:S.user.id,updated_by:S.user.id,updated_at:new Date().toISOString()};if(!v.name)throw new Error("Add a creature name.");if(v.profile_kind==="base")v.base_profile_id=null;const res=id?await db.from("creature_profiles").update(v).eq("id",id).eq("campaign_id",S.campaign.id):await db.from("creature_profiles").insert(v);if(res.error)throw res.error;await load();say("Creature profile saved.","success");}catch(error){say("Could not save profile: "+error.message,"error");}};
 $("#profile-form [name=profile_kind]").onchange=e=>{$("#base-profile").disabled=e.target.value!=="variant";};
 $("#reset-profile").onclick=()=>fillForm(null,null);
 $("#search").oninput=renderProfiles;$("#filter").onchange=renderProfiles;
 $("#quest-form").onsubmit=async e=>{e.preventDefault();if(!gm())return;const f=new FormData(e.currentTarget);if(!f.get("creature_id")||!f.get("world_page_id")){say("Choose a creature and a campaign record.","error");return;}const {error}=await db.from("creature_quest_links").insert({campaign_id:S.campaign.id,creature_id:f.get("creature_id"),world_page_id:f.get("world_page_id"),relationship:f.get("relationship"),notes:String(f.get("notes")||""),created_by:S.user.id});if(error){say("Could not link creature: "+error.message,"error");return;}await load();say("Creature linked to the campaign record.","success");};
 $("#encounter-form").onsubmit=async e=>{e.preventDefault();if(!gm())return;const f=new FormData(e.currentTarget),title=String(f.get("title")||"").trim();if(!title)return;const {error}=await db.from("encounters").insert({campaign_id:S.campaign.id,title,world_page_id:String(f.get("world_page_id")||"")||null,session_id:String(f.get("session_id")||"")||null,location:String(f.get("location")||""),visibility:String(f.get("visibility")||"gm"),created_by:S.user.id});if(error){say("Could not create encounter: "+error.message,"error");return;}e.currentTarget.reset();await load();say("Encounter created.","success");};
 document.querySelectorAll(".mod-form").forEach(form=>form.onsubmit=async e=>{e.preventDefault();const f=new FormData(form);try{const changes=JSON.parse(String(f.get("changes")||"{}"));if(!changes||typeof changes!=="object"||Array.isArray(changes))throw new Error("Changes must be a JSON object.");const {error}=await db.from("creature_profile_modifications").insert({campaign_id:S.campaign.id,profile_id:form.dataset.profile,label:String(f.get("label")||"").trim(),notes:String(f.get("notes")||""),changes,created_by:S.user.id,sort_order:S.mods.filter(m=>m.profile_id===form.dataset.profile).length});if(error)throw error;await load();say("Modification saved.","success");}catch(error){say("Could not save modification: "+error.message,"error");}});
 document.querySelectorAll(".roster-form").forEach(form=>form.onsubmit=addRoster);
 document.querySelectorAll(".state-form").forEach(form=>form.onsubmit=saveState);
 document.querySelectorAll("[data-edit]").forEach(b=>b.onclick=()=>fillForm(S.profiles.find(p=>p.id===b.dataset.edit),null));
 document.querySelectorAll("[data-variant]").forEach(b=>b.onclick=()=>{const p=S.profiles.find(x=>x.id===b.dataset.variant);fillForm({...p,id:null,name:p.name+" variant",visibility:"gm"},p.profile_kind==="base"?p.id:p.base_profile_id);});
 document.querySelectorAll("[data-archive]").forEach(b=>b.onclick=async()=>{const {error}=await db.from("creature_profiles").update({archived:true,updated_by:S.user.id,updated_at:new Date().toISOString()}).eq("id",b.dataset.archive).eq("campaign_id",S.campaign.id);if(error){say("Could not archive: "+error.message,"error");return;}await load();say("Profile archived.","success");});
 document.querySelectorAll("[data-mod-del]").forEach(b=>b.onclick=()=>removeRow("creature_profile_modifications",b.dataset.modDel,"Modification removed."));
 document.querySelectorAll("[data-link-del]").forEach(b=>b.onclick=()=>removeRow("creature_quest_links",b.dataset.linkDel,"Quest assignment removed."));
 document.querySelectorAll("[data-roster-del]").forEach(b=>b.onclick=()=>removeRow("encounter_creatures",b.dataset.rosterDel,"Creature removed from encounter."));
 document.querySelectorAll("[data-visible]").forEach(b=>b.onclick=async()=>{const r=S.roster.find(x=>x.id===b.dataset.visible);if(!r)return;const {error}=await db.from("encounter_creatures").update({visible_to_players:!r.visible_to_players}).eq("id",r.id).eq("campaign_id",S.campaign.id);if(error){say("Could not change visibility: "+error.message,"error");return;}await load();say("Encounter visibility updated.","success");});
 document.querySelectorAll("[data-enc-status]").forEach(x=>x.onchange=()=>updateEncounter(x.dataset.encStatus,{status:x.value}));
 document.querySelectorAll("[data-start]").forEach(b=>b.onclick=()=>startCombat(b.dataset.start));
 document.querySelectorAll("[data-next]").forEach(b=>b.onclick=()=>nextTurn(b.dataset.next));
}
async function removeRow(table,id,message){const {error}=await db.from(table).delete().eq("id",id).eq("campaign_id",S.campaign.id);if(error){say("Could not remove record: "+error.message,"error");return;}await load();say(message,"success");}
async function addRoster(e){
 e.preventDefault();if(!gm())return;const form=e.currentTarget,f=new FormData(form),p=S.profiles.find(x=>x.id===f.get("profile"));if(!p)return;
 const mod=S.mods.find(x=>x.id===f.get("mod")),snap={size:p.size,creature_type:p.creature_type,alignment:p.alignment,challenge_rating:p.challenge_rating,experience_points:p.experience_points,armor_class:p.armor_class,hit_points:p.hit_points,hit_dice:p.hit_dice,speed:p.speed,ability_scores:p.ability_scores,saving_throws:p.saving_throws,skills:p.skills,defenses:p.defenses,senses:p.senses,languages:p.languages,traits:p.traits,actions:p.actions,reactions:p.reactions,legendary_actions:p.legendary_actions};
 if(mod){if(mod.profile_id!==p.id){say("Choose a modification for the selected creature.","error");return;}Object.assign(snap,mod.changes||{});}
 const rr=roster(form.dataset.encounter),sort=rr.reduce((m,x)=>Math.max(m,x.sort_order),-1)+1,maximum=Number(snap.hit_points)||null;
 const {data,error}=await db.from("encounter_creatures").insert({campaign_id:S.campaign.id,encounter_id:form.dataset.encounter,profile_id:p.id,display_name:String(f.get("display")||"").trim()||p.name,quantity:Math.max(1,Math.floor(Number(f.get("quantity")||1))),initiative:nval(f.get("initiative")),sort_order:sort,visible_to_players:f.get("visible")==="true",public_hp_status:maximum?"unharmed":"unknown"}).select("id").single();
 if(error){say("Could not add creature: "+error.message,"error");return;}
 const stateResult=await db.from("encounter_creature_gm_state").insert({encounter_creature_id:data.id,campaign_id:S.campaign.id,current_hp:maximum,maximum_hp:maximum,armor_class:snap.armor_class,stat_snapshot:snap,modifications:mod?[{label:mod.label,changes:mod.changes}]:[]});
 if(stateResult.error){await db.from("encounter_creatures").delete().eq("id",data.id).eq("campaign_id",S.campaign.id);say("Private combat state failed and the roster entry was removed: "+stateResult.error.message,"error");return;}
 await load();say("Creature added to encounter.","success");
}
async function saveState(e){
 e.preventDefault();const form=e.currentTarget,row=S.roster.find(x=>x.id===form.dataset.roster);if(!row)return;const f=new FormData(form),hp=nval(f.get("hp")),max=nval(f.get("max")),ac=nval(f.get("ac"));
 const {error}=await db.from("encounter_creature_gm_state").upsert({encounter_creature_id:row.id,campaign_id:S.campaign.id,current_hp:hp,maximum_hp:max,armor_class:ac,gm_notes:String(f.get("notes")||""),updated_at:new Date().toISOString()},{onConflict:"encounter_creature_id"});
 if(error){say("Could not save private combat state: "+error.message,"error");return;}
 const {error:publicError}=await db.from("encounter_creatures").update({public_hp_status:hpStatus(hp,max),public_conditions:String(f.get("conditions")||"").trim()}).eq("id",row.id).eq("campaign_id",S.campaign.id);
 if(publicError){say("Private stats saved, but public status failed: "+publicError.message,"error");return;}await load();say("Combat state saved.","success");
}
async function updateEncounter(id,patch){const {error}=await db.from("encounters").update({...patch,updated_at:new Date().toISOString()}).eq("id",id).eq("campaign_id",S.campaign.id);if(error){say("Could not update encounter: "+error.message,"error");return;}await load();say("Encounter updated.","success");}
async function startCombat(id){const rows=combatOrder(id).filter(x=>Number(gmState(x.id)?.current_hp??1)>0);if(!rows.length){say("Add a creature before starting combat.","error");return;}await updateEncounter(id,{status:"active",current_round:1,active_sort_order:rows[0].sort_order});}
async function nextTurn(id){const e=S.encounters.find(x=>x.id===id),rows=combatOrder(id).filter(x=>Number(gmState(x.id)?.current_hp??1)>0);if(!e||!rows.length){say("No active combatants.","error");return;}let i=rows.findIndex(x=>x.sort_order===e.active_sort_order);if(i<0)i=-1;const next=i+1,round=(Number(e.current_round)||1)+(next>=rows.length?1:0),row=rows[next%rows.length];await updateEncounter(id,{status:"active",current_round:round,active_sort_order:row.sort_order});}
async function start(){
 const auth=await supabase.auth.getUser();S.user=auth.data?.user;if(!S.user){say("Sign in to Campaign Portal first, then open this module.","error");return;}$("#account").textContent=S.user.email||"Signed in";
 const {data,error}=await supabase.from("campaigns").select("id,owner_id,title").order("title");if(error){say("Could not load campaigns: "+error.message,"error");return;}S.campaigns=data||[];if(!S.campaigns.length){say("No campaigns available.","error");return;}
 const requested=new URLSearchParams(location.search).get("campaign");S.campaign=S.campaigns.find(c=>c.id===requested)||S.campaigns[0];
 $("#campaign-picker").innerHTML=S.campaigns.map(c=>'<option value="'+esc(c.id)+'">'+esc(c.title)+'</option>').join("");$("#campaign-picker").value=S.campaign.id;$("#campaign-picker").onchange=async e=>{S.campaign=S.campaigns.find(c=>c.id===e.target.value);await load();};await load();
}
start();