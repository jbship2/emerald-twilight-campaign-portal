/* Shared navigation for standalone campaign modules. */
(function(){
 const path=location.pathname.split("/").pop()||"index.html";
 const params=new URLSearchParams(location.search);
 const campaign=params.get("campaign");
 const entries=[
  ["index.html","⌂","Campaign Home","world"],
  ["character-builder.html","♙","Character Builder","characters"],
  ["rules-compendium.html","▤","Rules Compendium","rules"],
  ["creature-compendium.html","♜","Creatures","world"],
  ["item-compendium.html","◇","Items","tools"],
  ["homebrew.html","✧","Homebrew","rules"],
  ["world-events.html","⚑","World Events","world"],
  ["travel.html","➤","Travel & Journeys","world"],
  ["discoveries.html","✧","Discoveries","world"],
  ["regional-states.html","◈","Regional States","world"],
  ["campaign-import.html","⇧","Campaign Import","sessions"]
 ];
 const nav=document.createElement("nav");
 nav.className="site-module-nav";
 nav.setAttribute("aria-label","Campaign modules");
 for(const [href,icon,label,art] of entries){
  const a=document.createElement("a");
  a.classList.add("module-art-"+art);
  a.href="./"+href+(campaign?"?campaign="+encodeURIComponent(campaign):"");
  a.innerHTML='<span aria-hidden="true">'+icon+'</span><span>'+label+'</span>';
  if(path===href){a.classList.add("active");a.setAttribute("aria-current","page");}
  nav.append(a);
 }
 function mount(){
  const root=document.querySelector("#root");
  const main=root?.querySelector(".layout>main")||document.querySelector("body > .layout > main")||document.querySelector("main")||document.querySelector(".wrap");
  if(!main)return;
  const shell=root||document.body;
  if(!document.querySelector(".campaign-masthead")){
   const masthead=document.createElement("div");
   masthead.className="campaign-masthead";
   masthead.innerHTML='<div class="campaign-masthead-title"><div class="campaign-masthead-kicker">Your Campaign Workspace</div><h1>Campaign Portal</h1><div class="campaign-masthead-subtitle">✧ Your world · Your stories · Your adventures ✧</div></div>';
   const layout=main.closest(".layout")||main;
   layout.parentNode.insertBefore(masthead,layout);
  }
  if(nav.isConnected||main.querySelector(":scope > .site-module-nav"))return;
  /* The standalone character sheet has its own toolbar and a dynamically rendered
     #sheet main. Mount shared navigation above the sheet, not before its first panel. */
  if(main.id==="sheet"&&main.parentElement?.classList.contains("shell")){
   main.insertAdjacentElement("beforebegin",nav);
   document.body.classList.add("has-site-module-nav");
   return;
  }
  const header=main.querySelector(":scope > header, :scope > .top");
  if(header){
   header.classList.add("campaign-module-banner");
   header.style.setProperty("min-height","0","important");
   header.style.setProperty("margin","0 0 18px","important");
   header.style.setProperty("padding","12px 4px","important");
   header.style.setProperty("background","#111a15","important");
   header.style.setProperty("background-image","none","important");
   header.style.setProperty("border","0","important");
   header.style.setProperty("border-bottom","1px solid rgba(196,164,101,.32)","important");
   header.style.setProperty("border-radius","0","important");
   header.style.setProperty("box-shadow","none","important");
   header.insertAdjacentElement("afterend",nav);
  }
  else {const first=main.querySelector(":scope > section, :scope > .card");if(first)first.insertAdjacentElement("beforebegin",nav);else main.prepend(nav);}
  document.body.classList.add("has-site-module-nav");
 }
 mount();
 const observer=new MutationObserver(mount);
 observer.observe(document.body,{childList:true,subtree:true});
 setTimeout(()=>observer.disconnect(),10000);
})();