-- Default category tree and cross-campaign relationship guards.
create or replace function app_private.seed_campaign_item_categories(target_campaign_id uuid)
returns void language plpgsql security definer set search_path=''
as $$
begin
  insert into item_compendium.item_categories(campaign_id,name,slug,sort_order)
  values
    (target_campaign_id,'Weapons','weapons',10),
    (target_campaign_id,'Armor','armor',20),
    (target_campaign_id,'Adventuring Gear','adventuring-gear',30),
    (target_campaign_id,'Tools and Kits','tools-and-kits',40),
    (target_campaign_id,'Magic Items','magic-items',50),
    (target_campaign_id,'Consumables','consumables',60),
    (target_campaign_id,'Crafting Materials','crafting-materials',70),
    (target_campaign_id,'Trade Goods','trade-goods',80),
    (target_campaign_id,'Mounts and Vehicles','mounts-and-vehicles',90),
    (target_campaign_id,'Clothing','clothing',100),
    (target_campaign_id,'Services','services',110),
    (target_campaign_id,'Custom Campaign Items','custom-campaign-items',120)
  on conflict (campaign_id,slug) do nothing;

  insert into item_compendium.item_categories(campaign_id,parent_id,name,slug,sort_order)
  select target_campaign_id,p.id,c.name,p.slug||'-'||trim(both '-' from regexp_replace(lower(c.name),'[^a-z0-9]+','-','g')),c.sort_order
  from (values
    ('weapons','Simple melee',10),('weapons','Simple ranged',20),('weapons','Martial melee',30),('weapons','Martial ranged',40),('weapons','Ammunition',50),('weapons','Firearms',60),('weapons','Exotic and custom weapons',70),
    ('armor','Light armor',10),('armor','Medium armor',20),('armor','Heavy armor',30),('armor','Shields',40),('armor','Special and magical armor',50),
    ('adventuring-gear','Packs',10),('adventuring-gear','Containers',20),('adventuring-gear','Lighting',30),('adventuring-gear','Camping equipment',40),('adventuring-gear','Rope and climbing',50),('adventuring-gear','Travel equipment',60),('adventuring-gear','General utility',70),
    ('tools-and-kits','Artisan tools',10),('tools-and-kits','Gaming sets',20),('tools-and-kits','Musical instruments',30),('tools-and-kits','Specialized kits',40),
    ('magic-items','Magic weapons',10),('magic-items','Magic armor',20),('magic-items','Wondrous items',30),('magic-items','Rings',40),('magic-items','Rods',50),('magic-items','Staves',60),('magic-items','Wands',70),('magic-items','Artifacts',80),('magic-items','Sentient items',90),('magic-items','Cursed items',100),
    ('consumables','Potions',10),('consumables','Poisons',20),('consumables','Scrolls',30),('consumables','Food and drink',40),('consumables','Alchemical consumables',50),
    ('crafting-materials','Metals',10),('crafting-materials','Wood',20),('crafting-materials','Leather and cloth',30),('crafting-materials','Gems and minerals',40),('crafting-materials','Alchemical ingredients',50),('crafting-materials','Monster components',60),('crafting-materials','Rare and magical materials',70),
    ('trade-goods','Livestock',10),('trade-goods','Commodities',20),('trade-goods','Art and jewelry',30),('trade-goods','Precious materials',40),('trade-goods','General merchandise',50),
    ('mounts-and-vehicles','Land mounts',10),('mounts-and-vehicles','Water mounts',20),('mounts-and-vehicles','Land vehicles',30),('mounts-and-vehicles','Water vehicles',40),('mounts-and-vehicles','Air vehicles',50),('mounts-and-vehicles','Special transportation',60),
    ('clothing','Common clothing',10),('clothing','Fine clothing',20),('clothing','Specialized clothing',30),('clothing','Armor-related clothing',40),('clothing','Magical clothing',50),
    ('services','Transportation',10),('services','Lodging',20),('services','Hirelings',30),('services','Professional services',40),('services','Training',50),('services','Crafting services',60),
    ('custom-campaign-items','Campaign inventions',10),('custom-campaign-items','Unique equipment',20),('custom-campaign-items','Special artifacts',30),('custom-campaign-items','Custom magic items',40),('custom-campaign-items','Story objects',50)
  ) as c(parent_slug,name,sort_order)
  join item_compendium.item_categories p on p.campaign_id=target_campaign_id and p.slug=c.parent_slug
  on conflict (campaign_id,slug) do nothing;
end;
$$;
revoke all on function app_private.seed_campaign_item_categories(uuid) from public, anon, authenticated;

create or replace function app_private.seed_new_campaign_item_categories()
returns trigger language plpgsql security definer set search_path=''
as $$ begin perform app_private.seed_campaign_item_categories(new.id); return new; end $$;

select app_private.seed_campaign_item_categories(id) from public.campaigns;

-- GM edits may change updated_by without changing original created_by.
drop policy if exists campaign_items_manage_gm on item_compendium.campaign_items;
create policy campaign_items_insert_gm on item_compendium.campaign_items for insert to authenticated
with check (app_private.current_campaign_role(campaign_id) = 'gm' and created_by = (select auth.uid()));
create policy campaign_items_update_gm on item_compendium.campaign_items for update to authenticated
using (app_private.current_campaign_role(campaign_id) = 'gm')
with check (app_private.current_campaign_role(campaign_id) = 'gm');
create policy campaign_items_delete_gm on item_compendium.campaign_items for delete to authenticated
using (app_private.current_campaign_role(campaign_id) = 'gm');

create or replace function app_private.enforce_campaign_item_relationships()
returns trigger language plpgsql set search_path=''
as $$
declare item_campaign uuid; related_campaign uuid;
begin
  if tg_table_name='item_categories' then
    if new.parent_id is not null then
      select campaign_id into related_campaign from item_compendium.item_categories where id=new.parent_id;
      if related_campaign is distinct from new.campaign_id then raise exception 'Category parent must belong to the same campaign'; end if;
    end if;
  elsif tg_table_name='campaign_items' then
    if new.category_id is not null then
      select campaign_id into related_campaign from item_compendium.item_categories where id=new.category_id;
      if related_campaign is distinct from new.campaign_id then raise exception 'Item category must belong to the same campaign'; end if;
    end if;
  elsif tg_table_name='item_set_components' then
    select campaign_id into item_campaign from item_compendium.campaign_items where id=new.set_item_id;
    select campaign_id into related_campaign from item_compendium.campaign_items where id=new.component_item_id;
    if item_campaign is distinct from new.campaign_id or related_campaign is distinct from new.campaign_id then raise exception 'Set items must belong to the same campaign'; end if;
  elsif tg_table_name='item_crafting_recipes' then
    select campaign_id into item_campaign from item_compendium.campaign_items where id=new.finished_item_id;
    if item_campaign is distinct from new.campaign_id then raise exception 'Recipe item must belong to the same campaign'; end if;
  elsif tg_table_name='item_recipe_materials' then
    select campaign_id into item_campaign from item_compendium.item_crafting_recipes where id=new.recipe_id;
    select campaign_id into related_campaign from item_compendium.campaign_items where id=new.material_item_id;
    if item_campaign is distinct from new.campaign_id or related_campaign is distinct from new.campaign_id then raise exception 'Recipe references must belong to the same campaign'; end if;
  elsif tg_table_name='item_recipe_requirements' then
    select campaign_id into item_campaign from item_compendium.item_crafting_recipes where id=new.recipe_id;
    if item_campaign is distinct from new.campaign_id then raise exception 'Recipe requirements must belong to the same campaign'; end if;
  elsif tg_table_name='campaign_item_inventory' then
    select campaign_id into item_campaign from item_compendium.campaign_items where id=new.item_id;
    if item_campaign is distinct from new.campaign_id then raise exception 'Inventory item must belong to the same campaign'; end if;
    if new.character_id is not null then
      select campaign_id into related_campaign from public.characters where id=new.character_id;
      if related_campaign is distinct from new.campaign_id then raise exception 'Inventory character must belong to the same campaign'; end if;
    end if;
    if new.holder_page_id is not null then
      select campaign_id into related_campaign from public.world_pages where id=new.holder_page_id;
      if related_campaign is distinct from new.campaign_id then raise exception 'Inventory holder must belong to the same campaign'; end if;
    end if;
  elsif tg_table_name='campaign_item_links' then
    select campaign_id into item_campaign from item_compendium.campaign_items where id=new.item_id;
    select campaign_id into related_campaign from public.world_pages where id=new.world_page_id;
    if item_campaign is distinct from new.campaign_id or related_campaign is distinct from new.campaign_id then raise exception 'Item links must remain within one campaign'; end if;
  end if;
  return new;
end $$;
create trigger item_categories_campaign_guard before insert or update on item_compendium.item_categories for each row execute function app_private.enforce_campaign_item_relationships();
create trigger item_set_components_campaign_guard before insert or update on item_compendium.item_set_components for each row execute function app_private.enforce_campaign_item_relationships();
create trigger item_crafting_recipes_campaign_guard before insert or update on item_compendium.item_crafting_recipes for each row execute function app_private.enforce_campaign_item_relationships();
create trigger item_recipe_materials_campaign_guard before insert or update on item_compendium.item_recipe_materials for each row execute function app_private.enforce_campaign_item_relationships();
create trigger item_recipe_requirements_campaign_guard before insert or update on item_compendium.item_recipe_requirements for each row execute function app_private.enforce_campaign_item_relationships();
create trigger campaign_item_inventory_campaign_guard before insert or update on item_compendium.campaign_item_inventory for each row execute function app_private.enforce_campaign_item_relationships();
create trigger campaign_item_links_campaign_guard before insert or update on item_compendium.campaign_item_links for each row execute function app_private.enforce_campaign_item_relationships();
