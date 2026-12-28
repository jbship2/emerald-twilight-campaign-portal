import { createClient } from "https://esm.sh/@supabase/supabase-js@2.112.3";
const DEFAULT_URL="https://kirqikufejgffprpzxdc.supabase.co";
const DEFAULT_KEY="sb_publishable_Wk6eYBtkMLSKcP-ZWRUCug_4Gz-os3r";
const esc=s=>String(s??"").replace(/[&<>"']/g,c=>({"&":"&amp;","<":"&lt;",">":"&gt;",'"':"&quot;","'":"&#39;"}[c]));
const slugify=s=>String(s||"").toLowerCase().normalize("NFKD").replace(/[^a-z0-9]+/g,"-").replace(/^-|-$/g,"").slice(0,120);
const supabase=createClient(localStorage.getItem("campaign-portal-project-url")||DEFAULT_URL,localStorage.getItem("campaign-portal-publishable-key")||DEFAULT_KEY,{auth:{persistSession:true,autoRefreshToken:true,detectSessionInUrl:true}});
if(!document.getElementById("search")){
 const inject=()=>{const nav=document.querySelector('nav[aria-label$="campaign navigation"]');if(!nav||nav.querySelector("[data-open-rules]"))return;const b=document.createElement("button");b.type="button";b.dataset.openRules="";b.textContent="◇ Rules compendium";b.style.cssText="border:0;background:transparent;text-align:left;color:var(--muted);padding:10px 12px;border-radius:8px;cursor:pointer";b.addEventListener("click",()=>{const active=localStorage.getItem("campaign-portal-active-campaign");location.href="rules-compendium.html"+(active?"?campaign="+encodeURIComponent(active):"");});const item=nav.querySelector("[data-open-compendium]");if(item)item.insertAdjacentElement("afterend",b);else{const world=nav.querySelector('[data-tab="world"]');if(world)world.insertAdjacentElement("afterend",b);else nav.append(b);}};new MutationObserver(inject).observe(document.body,{childList:true,subtree:true});inject();
}else{
 const $=s=>document.querySelector(s);
 let user=null,campaign=null,role="player",entries=[],homebrew=[],mode="rules",selected=null,displayLimit=100;
 const say=(m,k="")=>{const n=$("#status");n.textContent=m;n.className="notice"+(k?" "+k:"");};
 const labelRuleset=v=>v==="both"?"2014 + 2024":v;
 function filtered(){
  const q=$("#search").value.trim().toLowerCase(),rs=$("#ruleset").value,cat=$("#category").value;
  return entries.filter(x=>(rs==="all"||x.ruleset_version===rs||x.ruleset_version==="both")&&(cat==="all"||x.category===cat)&&(!q||[x.name,x.short_summary,x.rules_text,(x.tags||[]).join(" ")].join(" ").toLowerCase().includes(q)));
 }
 function detail(x,isHomebrew=false){
  selected=x;
  const src=x.rules_sources||{};
  const mechanics=x.mechanics&&Object.keys(x.mechanics).length?'<h3>Structured mechanics</h3><pre>'+esc(JSON.stringify(x.mechanics,null,2))+'</pre>':"";
  const attribution=src.attribution_text||x.attribution_text||"";
  const sourceUrl=src.source_url||x.source_url||"";
  const refPages={class:"classes",subclass:"classes",feat:"feats",spell:"spells",background:"backgrounds",species:"races",weapon:"items",armor:"items",equipment:"items",tool:"items",creature:"bestiary",condition:"conditionsdiseases",language:"languages",optional_rule:"variantrules",vehicle:"vehicles",hazard:"trapshazards",action:"actions"};
  const refPage=refPages[x.category]||null;
  const referenceLink=refPage?'<p class="small"><a href="https://5e.tools/'+refPage+'.html" target="_blank" rel="noopener">Cross-check in 5e.tools ↗</a> · <a href="https://github.com/5etools-mirror-3/5etools-src/releases/tag/v2.42.1" target="_blank" rel="noopener">Audited source release v2.42.1 ↗</a></p>':'<p class="small"><a href="https://github.com/5etools-mirror-3/5etools-src/releases/tag/v2.42.1" target="_blank" rel="noopener">5e.tools audited source release v2.42.1 ↗</a></p>';
  $("#detail").innerHTML='<div class="eyebrow">'+esc(isHomebrew?"GM-approved homebrew":x.category||"Rules entry")+'</div><h2>'+esc(x.name||x.title)+'</h2><div class="muted small">'+esc(labelRuleset(x.ruleset_version||x.ruleset||""))+' · '+esc(x.publication_status||x.approval_status||"approved")+'</div><p>'+esc(x.short_summary||x.summary||"")+'</p><div style="white-space:pre-wrap">'+esc(x.rules_text||x.content?.description||x.content?.text||"")+'</div>'+mechanics+referenceLink+(sourceUrl?'<p class="small"><a href="'+esc(sourceUrl)+'" target="_blank" rel="noopener">Open source reference ↗</a></p>':"")+(attribution?'<details><summary>License and attribution</summary><p class="small">'+esc(attribution)+'</p></details>':"")+(x.source_reference?'<p class="muted small">Reference: '+esc(x.source_reference)+'</p>':"");
 }
 function render(){
  const list=$("#entries");
  if(mode==="homebrew"){
   $("#result-count").textContent=homebrew.length+" approved homebrew entries";
   list.innerHTML=homebrew.length?homebrew.map((x,i)=>'<article class="entry"><div class="right"><span class="badge">'+esc(x.category)+'</span><span class="badge">'+esc(x.ruleset)+'</span></div><h3><button class="wiki-open" data-homebrew="'+i+'">'+esc(x.title)+'</button></h3><p>'+esc(x.summary||"")+'</p><div class="muted small">Approved campaign content</div></article>').join(""):'<div class="panel muted">No GM-approved homebrew has been published for this campaign yet. Player proposals remain in the character-builder workshop until approved.</div>';
   list.querySelectorAll("[data-homebrew]").forEach(b=>b.addEventListener("click",()=>detail(homebrew[Number(b.dataset.homebrew)],true)));
   return;
  }
  const rows=filtered(),shown=rows.slice(0,displayLimit);$("#result-count").textContent="Showing "+shown.length+" of "+rows.length+" entries";
  list.innerHTML=rows.length?shown.map((x,i)=>'<article class="entry"><div class="right"><span class="badge">'+esc(x.category)+'</span><span class="badge">'+esc(labelRuleset(x.ruleset_version))+'</span>'+(x.campaign_id?'<span class="badge">Campaign</span>':'<span class="badge">SRD</span>')+'</div><h3><button class="wiki-open" data-entry="'+i+'">'+esc(x.name)+'</button></h3><p>'+esc(x.short_summary||"No summary provided.")+'</p><div class="muted small">'+esc(x.source_reference||x.rules_sources?.source_name||"Campaign reference")+'</div></article>').join(""):'<div class="panel"><h3>No entries found</h3><p class="muted">The modular library is ready, but no SRD entries have been imported yet. Add GM campaign entries here, or populate the open rules catalog from SRD 5.1 / SRD 5.2.1 with required attribution.</p></div>';
  list.querySelectorAll("[data-entry]").forEach(b=>b.addEventListener("click",()=>detail(rows[Number(b.dataset.entry)])));
  if(rows.length>shown.length){const more=document.createElement("button");more.type="button";more.className="btn secondary";more.textContent="Show next 100";more.dataset.loadMore="";list.append(more);more.addEventListener("click",()=>{displayLimit+=100;render();});}
 }
 async function loadAllRules(){const all=[];let from=0;while(true){const {data,error}=await supabase.from("rules_entries").select("*,rules_sources(source_name,source_url,license_code,attribution_text,is_reference_only)").order("name").order("id").range(from,from+999);if(error)return {data:null,error};all.push(...(data||[]));if((data||[]).length<1000)break;from+=1000;if(from>10000)break;}return {data:all,error:null};}
 async function load(){
  say("Loading rules and approved campaign content…");
  const [r,h]=await Promise.all([
   loadAllRules(),
   supabase.from("campaign_homebrew").select("*").eq("campaign_id",campaign.id).eq("approval_status","approved").order("title").limit(500)
  ]);
  if(r.error){say("Could not load rules library: "+r.error.message,"error");return;}
  entries=r.data||[];homebrew=h.error?[]:(h.data||[]);displayLimit=100;
  $("#add-entry").classList.toggle("hidden",role!=="gm");
  $("#campaign-label").textContent=campaign.title+" · "+(role==="gm"?"GM":"Player")+" · default rules: "+campaign.ruleset_version+(campaign.allow_2014_compatibility?" · 2014 compatibility enabled":"");
  say("Rules library connected. "+entries.length+" rules entries and "+homebrew.length+" approved homebrew entries available.","success");render();
 }
 async function start(){
  const {data:{session},error}=await supabase.auth.getSession();
  if(error||!session){say("Sign in through the campaign portal first, then reopen this page.","error");return;}
  user=session.user;
  const campaignId=new URLSearchParams(location.search).get("campaign")||localStorage.getItem("campaign-portal-active-campaign");
  if(!campaignId){say("No active campaign was selected. Open this page from inside the campaign portal.","error");return;}
  const {data:c,error:ce}=await supabase.from("campaigns").select("id,title,owner_id,ruleset_version,allow_2014_compatibility").eq("id",campaignId).maybeSingle();
  if(ce||!c){say("Campaign access could not be confirmed: "+(ce?.message||"campaign not found"),"error");return;}
  campaign=c;
  const {data:m,error:me}=await supabase.from("campaign_memberships").select("role,status").eq("campaign_id",c.id).eq("user_id",user.id).maybeSingle();
  if(me){say("Could not verify campaign membership: "+me.message,"error");return;}
  if(c.owner_id===user.id||m?.role==="gm")role="gm";
  else if(m?.status==="active"&&["player","spectator"].includes(m.role))role=m.role;
  else{say("Your account is not an active member of this campaign.","error");return;}
  await load();
 }
 $("#search").addEventListener("input",()=>{displayLimit=100;render()});$("#ruleset").addEventListener("change",()=>{displayLimit=100;render()});$("#category").addEventListener("change",()=>{displayLimit=100;render()});
 $("#show-open").addEventListener("click",()=>{mode="rules";$("#show-open").classList.remove("secondary");$("#show-homebrew").classList.add("secondary");render();});
 $("#show-homebrew").addEventListener("click",()=>{mode="homebrew";$("#show-homebrew").classList.remove("secondary");$("#show-open").classList.add("secondary");$("#detail").innerHTML='<div class="muted">Select an approved homebrew entry to view it.</div>';render();});
 $("#add-entry").addEventListener("click",()=>{$("#editor").classList.remove("hidden");$("#editor").scrollIntoView({behavior:"smooth"});});
 $("#cancel-entry").addEventListener("click",()=>$("#editor").classList.add("hidden"));
 $("#entry-form").addEventListener("submit",async e=>{
  e.preventDefault();if(role!=="gm")return;
  let mechanics={};try{mechanics=$("#entry-mechanics").value.trim()?JSON.parse($("#entry-mechanics").value):{};}catch{say("Mechanics must be valid JSON.","error");return;}
  const name=$("#entry-name").value.trim(),category=$("#entry-category").value,ruleset_version=$("#entry-ruleset").value;
  const payload={campaign_id:campaign.id,ruleset_version,category,slug:slugify(name),name,short_summary:$("#entry-summary").value.trim(),rules_text:$("#entry-text").value.trim(),mechanics,tags:$("#entry-tags").value.split(",").map(x=>x.trim()).filter(Boolean),source_url:$("#entry-source").value.trim(),publication_status:$("#entry-status").value};
  if(!payload.slug){say("Enter a valid name.","error");return;}
  const {error}=await supabase.from("rules_entries").insert(payload);
  if(error){say("Could not save entry: "+error.message,"error");return;}
  $("#entry-form").reset();$("#editor").classList.add("hidden");say("Campaign rules entry saved.","success");await load();
 });
 $("#signout").addEventListener("click",async()=>{await supabase.auth.signOut();location.href="./";});
 supabase.auth.onAuthStateChange((event,session)=>{if(event==="SIGNED_OUT"){location.href="./";}});
 start();
}