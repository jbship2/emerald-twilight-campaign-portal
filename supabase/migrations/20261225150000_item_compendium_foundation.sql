-- Campaign item catalog foundation. Apply only to the Emerald Twilight campaign project.
-- Catalog records are campaign-scoped; ownership and stock live in separate relations.
create schema if not exists item_compendium;
revoke all on schema item_compendium from public, anon;
grant usage on schema item_compendium to authenticated;
create table if not exists item_compendium.item_categories (
  id uuid primary key default gen_random_uuid(),
  campaign_id uuid not null references public.campaigns(id) on delete cascade,
  parent_id uuid references item_compendium.item_categories(id) on delete set null,
  name text not null,
  slug text not null,
  sort_order integer not null default 0,
  created_at timestamptz not null default now(),
  unique (campaign_id, slug)
);
create index if not exists item_categories_parent_idx on item_compendium.item_categories(campaign_id, parent_id, sort_order);

create table if not exists item_compendium.campaign_items (
  id uuid primary key default gen_random_uuid(),
  campaign_id uuid not null references public.campaigns(id) on delete cascade,
  category_id uuid references item_compendium.item_categories(id) on delete set null,
  name text not null,
  item_type text not null default 'mundane',
  subcategory text,
  description text not null default '',
  mechanics jsonb not null default '{}'::jsonb,
  cost_amount numeric(12,2) check (cost_amount is null or cost_amount >= 0),
  currency text check (currency is null or currency in ('cp','sp','ep','gp','pp')),
  weight numeric(10,3) check (weight is null or weight >= 0),
  rarity text check (rarity is null or rarity in ('common','uncommon','rare','very rare','legendary','artifact','unknown')),
  attunement text not null default 'not_required' check (attunement in ('required','not_required','conditional','unknown')),
  source_reference text,
  edition text,
  craftable boolean not null default false,
  crafting_time text,
  crafting_cost numeric(12,2) check (crafting_cost is null or crafting_cost >= 0),
  crafting_currency text check (crafting_currency is null or crafting_currency in ('cp','sp','ep','gp','pp')),
  image_url text,
  notes text not null default '',
  visibility public.content_visibility not null default 'members',
  archived boolean not null default false,
  created_by uuid not null references auth.users(id) on delete restrict,
  updated_by uuid references auth.users(id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint campaign_items_mechanics_object check (jsonb_typeof(mechanics) = 'object')
);
create index if not exists campaign_items_catalog_idx on item_compendium.campaign_items(campaign_id, category_id, lower(name));
create index if not exists campaign_items_rarity_idx on item_compendium.campaign_items(campaign_id, rarity) where archived = false;
create index if not exists campaign_items_search_idx on item_compendium.campaign_items using gin (to_tsvector('english', coalesce(name,'') || ' ' || coalesce(description,'') || ' ' || coalesce(notes,'') || ' ' || coalesce(mechanics::text,'')));
create index if not exists campaign_items_tags_idx on item_compendium.campaign_items using gin ((mechanics->'tags'));

create table if not exists item_compendium.item_set_components (
  id uuid primary key default gen_random_uuid(),
  campaign_id uuid not null references public.campaigns(id) on delete cascade,
  set_item_id uuid not null references item_compendium.campaign_items(id) on delete cascade,
  component_item_id uuid not null references item_compendium.campaign_items(id) on delete restrict,
  quantity numeric(10,2) not null default 1 check (quantity > 0),
  component_description text not null default '',
  removable_or_sellable boolean not null default true,
  sort_order integer not null default 0,
  unique (set_item_id, component_item_id)
);
create index if not exists item_set_components_parent_idx on item_compendium.item_set_components(campaign_id, set_item_id, sort_order);

create table if not exists item_compendium.item_crafting_recipes (
  id uuid primary key default gen_random_uuid(),
  campaign_id uuid not null references public.campaigns(id) on delete cascade,
  finished_item_id uuid not null unique references item_compendium.campaign_items(id) on delete cascade,
  description text not null default '',
  crafting_time text,
  cost_amount numeric(12,2) check (cost_amount is null or cost_amount >= 0),
  currency text check (currency is null or currency in ('cp','sp','ep','gp','pp')),
  custom_rules text not null default '',
  crafting_location text,
  created_by uuid not null references auth.users(id) on delete restrict,
  updated_at timestamptz not null default now()
);
create table if not exists item_compendium.item_recipe_materials (
  id uuid primary key default gen_random_uuid(),
  campaign_id uuid not null references public.campaigns(id) on delete cascade,
  recipe_id uuid not null references item_compendium.item_crafting_recipes(id) on delete cascade,
  material_item_id uuid not null references item_compendium.campaign_items(id) on delete restrict,
  quantity numeric(10,3) not null default 1 check (quantity > 0),
  unit text not null default 'each',
  consumed boolean not null default true,
  unique (recipe_id, material_item_id)
);
create index if not exists item_recipe_materials_recipe_idx on item_compendium.item_recipe_materials(campaign_id, recipe_id);
create table if not exists item_compendium.item_recipe_requirements (
  id uuid primary key default gen_random_uuid(),
  campaign_id uuid not null references public.campaigns(id) on delete cascade,
  recipe_id uuid not null references item_compendium.item_crafting_recipes(id) on delete cascade,
  requirement_kind text not null check (requirement_kind in ('tool','proficiency','location','other')),
  label text not null,
  notes text not null default '',
  unique (recipe_id, requirement_kind, label)
);

-- A catalog item existing does not imply any character or merchant owns it.
create table if not exists item_compendium.campaign_item_inventory (
  id uuid primary key default gen_random_uuid(),
  campaign_id uuid not null references public.campaigns(id) on delete cascade,
  item_id uuid not null references item_compendium.campaign_items(id) on delete restrict,
  holder_kind text not null check (holder_kind in ('character','npc','shop','location','quest','event','faction')),
  character_id uuid references public.characters(id) on delete cascade,
  holder_page_id uuid references public.world_pages(id) on delete cascade,
  quantity numeric(12,2) not null default 1 check (quantity >= 0),
  equipped boolean not null default false,
  notes text not null default '',
  created_by uuid not null references auth.users(id) on delete restrict,
  updated_at timestamptz not null default now(),
  constraint campaign_item_inventory_holder_check check (
    (holder_kind = 'character' and character_id is not null and holder_page_id is null)
    or (holder_kind <> 'character' and holder_page_id is not null and character_id is null)
  )
);
create index if not exists campaign_item_inventory_item_idx on item_compendium.campaign_item_inventory(campaign_id, item_id);
create index if not exists campaign_item_inventory_holder_idx on item_compendium.campaign_item_inventory(campaign_id, holder_kind, holder_page_id);

create table if not exists item_compendium.campaign_item_links (
  campaign_id uuid not null references public.campaigns(id) on delete cascade,
  item_id uuid not null references item_compendium.campaign_items(id) on delete cascade,
  world_page_id uuid not null references public.world_pages(id) on delete cascade,
  relationship text not null check (relationship in ('quest','lore','event','faction','location','reward','other')),
  notes text not null default '',
  created_at timestamptz not null default now(),
  primary key (item_id, world_page_id, relationship)
);
create index if not exists campaign_item_links_page_idx on item_compendium.campaign_item_links(campaign_id, world_page_id);

alter table item_compendium.item_categories enable row level security;
alter table item_compendium.campaign_items enable row level security;
alter table item_compendium.item_set_components enable row level security;
alter table item_compendium.item_crafting_recipes enable row level security;
alter table item_compendium.item_recipe_materials enable row level security;
alter table item_compendium.item_recipe_requirements enable row level security;
alter table item_compendium.campaign_item_inventory enable row level security;
alter table item_compendium.campaign_item_links enable row level security;

create policy item_categories_read_member on item_compendium.item_categories for select to authenticated
using (app_private.current_campaign_role(campaign_id) is not null);
create policy item_categories_manage_gm on item_compendium.item_categories for all to authenticated
using (app_private.current_campaign_role(campaign_id) = 'gm')
with check (app_private.current_campaign_role(campaign_id) = 'gm');

create policy campaign_items_read_visibility on item_compendium.campaign_items for select to authenticated
using (app_private.can_view_campaign_record(campaign_id, visibility));
create policy campaign_items_manage_gm on item_compendium.campaign_items for all to authenticated
using (app_private.current_campaign_role(campaign_id) = 'gm')
with check (app_private.current_campaign_role(campaign_id) = 'gm' and created_by = (select auth.uid()));

create policy item_set_components_read on item_compendium.item_set_components for select to authenticated
using (app_private.current_campaign_role(campaign_id) is not null);
create policy item_set_components_manage_gm on item_compendium.item_set_components for all to authenticated
using (app_private.current_campaign_role(campaign_id) = 'gm')
with check (app_private.current_campaign_role(campaign_id) = 'gm');

create policy item_crafting_recipes_read on item_compendium.item_crafting_recipes for select to authenticated
using (app_private.current_campaign_role(campaign_id) is not null);
create policy item_crafting_recipes_manage_gm on item_compendium.item_crafting_recipes for all to authenticated
using (app_private.current_campaign_role(campaign_id) = 'gm')
with check (app_private.current_campaign_role(campaign_id) = 'gm' and created_by = (select auth.uid()));
create policy item_recipe_materials_read on item_compendium.item_recipe_materials for select to authenticated
using (app_private.current_campaign_role(campaign_id) is not null);
create policy item_recipe_materials_manage_gm on item_compendium.item_recipe_materials for all to authenticated
using (app_private.current_campaign_role(campaign_id) = 'gm')
with check (app_private.current_campaign_role(campaign_id) = 'gm');
create policy item_recipe_requirements_read on item_compendium.item_recipe_requirements for select to authenticated
using (app_private.current_campaign_role(campaign_id) is not null);
create policy item_recipe_requirements_manage_gm on item_compendium.item_recipe_requirements for all to authenticated
using (app_private.current_campaign_role(campaign_id) = 'gm')
with check (app_private.current_campaign_role(campaign_id) = 'gm');

create policy campaign_item_inventory_read on item_compendium.campaign_item_inventory for select to authenticated
using (
  app_private.current_campaign_role(campaign_id) = 'gm'
  or (
    app_private.current_campaign_role(campaign_id) in ('player','spectator')
    and exists (select 1 from item_compendium.campaign_items i where i.id = campaign_item_inventory.item_id and app_private.can_view_campaign_record(i.campaign_id, i.visibility))
    and (
      (character_id is not null and exists (select 1 from public.characters c where c.id = campaign_item_inventory.character_id and (c.owner_user_id = (select auth.uid()) or app_private.can_view_campaign_record(c.campaign_id,c.visibility))))
      or (holder_page_id is not null and exists (select 1 from public.world_pages p where p.id = campaign_item_inventory.holder_page_id and app_private.can_view_campaign_record(p.campaign_id,p.visibility)))
    )
  )
);
create policy campaign_item_inventory_insert on item_compendium.campaign_item_inventory for insert to authenticated
with check (
  created_by = (select auth.uid()) and (
    app_private.current_campaign_role(campaign_id) = 'gm'
    or (holder_kind = 'character' and exists (select 1 from public.characters c where c.id = character_id and c.owner_user_id = (select auth.uid()) and c.campaign_id = campaign_item_inventory.campaign_id))
  )
);
create policy campaign_item_inventory_update on item_compendium.campaign_item_inventory for update to authenticated
using (
  app_private.current_campaign_role(campaign_id) = 'gm'
  or (holder_kind = 'character' and exists (select 1 from public.characters c where c.id = character_id and c.owner_user_id = (select auth.uid()) and c.campaign_id = campaign_item_inventory.campaign_id))
)
with check (
  app_private.current_campaign_role(campaign_id) = 'gm'
  or (holder_kind = 'character' and exists (select 1 from public.characters c where c.id = character_id and c.owner_user_id = (select auth.uid()) and c.campaign_id = campaign_item_inventory.campaign_id))
);
create policy campaign_item_inventory_delete_gm on item_compendium.campaign_item_inventory for delete to authenticated
using (app_private.current_campaign_role(campaign_id) = 'gm');

create policy campaign_item_links_read on item_compendium.campaign_item_links for select to authenticated
using (
  app_private.current_campaign_role(campaign_id) = 'gm'
  or (exists (select 1 from item_compendium.campaign_items i where i.id = campaign_item_links.item_id and app_private.can_view_campaign_record(i.campaign_id,i.visibility))
      and exists (select 1 from public.world_pages p where p.id = campaign_item_links.world_page_id and app_private.can_view_campaign_record(p.campaign_id,p.visibility)))
);
create policy campaign_item_links_manage_gm on item_compendium.campaign_item_links for all to authenticated
using (app_private.current_campaign_role(campaign_id) = 'gm')
with check (app_private.current_campaign_role(campaign_id) = 'gm');

grant select on item_compendium.item_categories, item_compendium.campaign_items, item_compendium.item_set_components,
 item_compendium.item_crafting_recipes, item_compendium.item_recipe_materials, item_compendium.item_recipe_requirements,
 item_compendium.campaign_item_inventory, item_compendium.campaign_item_links to authenticated;
grant insert, update, delete on item_compendium.item_categories, item_compendium.campaign_items, item_compendium.item_set_components,
 item_compendium.item_crafting_recipes, item_compendium.item_recipe_materials, item_compendium.item_recipe_requirements,
 item_compendium.campaign_item_inventory, item_compendium.campaign_item_links to authenticated;
