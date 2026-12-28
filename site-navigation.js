/* Shared navigation for standalone Emerald Twilight modules. */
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
  ["campaign-import.html","⇧","Campaign Import","sessions"]
 ];
 const nav=document.createElement("nav");
 nav.className="site-module-nav";
 nav.setAttribute("aria-label","Emerald Twilight modules");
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
  if(!main||main.querySelector(":scope > .site-module-nav"))return;
  const header=main.querySelector(":scope > header, :scope > .top");
  if(header){header.classList.add("campaign-module-banner");header.insertAdjacentElement("afterend",nav);}
  else {const first=main.querySelector(":scope > section, :scope > .card");if(first)first.insertAdjacentElement("beforebegin",nav);else main.prepend(nav);}
  document.body.classList.add("has-site-module-nav");
 }
 mount();
 const observer=new MutationObserver(mount);
 observer.observe(document.body,{childList:true,subtree:true});
 setTimeout(()=>observer.disconnect(),10000);
})();