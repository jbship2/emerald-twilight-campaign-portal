-- Refresh feat metadata from the SRD-flagged entries in 5etools v2.42.1.
update public.rules_entries e
set mechanics=v.mechanics,prerequisites=v.prerequisites,source_reference=v.source_reference,updated_at=now()
from (values
('2014','Grappler','{}'::jsonb,'[{"ability":[{"str":13}]}]'::jsonb,'5etools v2.42.1 · PHB'),
('2024','Ability Score Improvement','{"category":"G","ability":[{"choose":{"from":["str","dex","con","int","wis","cha"],"amount":2},"hidden":true},{"choose":{"from":["str","dex","con","int","wis","cha"],"count":2},"hidden":true}],"repeatable":true}'::jsonb,'[{"level":4}]'::jsonb,'5etools v2.42.1 · XPHB'),
('2024','Alert','{"category":"O"}'::jsonb,'{}'::jsonb,'5etools v2.42.1 · XPHB'),
('2024','Archery','{"category":"FS"}'::jsonb,'[{"feature":["Fighting Style"]}]'::jsonb,'5etools v2.42.1 · XPHB'),
('2024','Boon of Combat Prowess','{"category":"EB","ability":[{"choose":{"from":["str","dex","con","int","wis","cha"]},"max":30}]}'::jsonb,'[{"level":19}]'::jsonb,'5etools v2.42.1 · XPHB'),
('2024','Boon of Dimensional Travel','{"category":"EB","ability":[{"choose":{"from":["str","dex","con","int","wis","cha"]},"max":30}]}'::jsonb,'[{"level":19}]'::jsonb,'5etools v2.42.1 · XPHB'),
('2024','Boon of Fate','{"category":"EB","ability":[{"choose":{"from":["str","dex","con","int","wis","cha"]},"max":30}]}'::jsonb,'[{"level":19}]'::jsonb,'5etools v2.42.1 · XPHB'),
('2024','Boon of Irresistible Offense','{"category":"EB","ability":[{"choose":{"from":["str","dex"]},"max":30}]}'::jsonb,'[{"level":19}]'::jsonb,'5etools v2.42.1 · XPHB'),
('2024','Boon of Spell Recall','{"category":"EB","ability":[{"choose":{"from":["int","wis","cha"]},"max":30}]}'::jsonb,'[{"level":19,"spellcasting2020":true}]'::jsonb,'5etools v2.42.1 · XPHB'),
('2024','Boon of the Night Spirit','{"category":"EB","ability":[{"choose":{"from":["str","dex","con","int","wis","cha"]},"max":30}]}'::jsonb,'[{"level":19}]'::jsonb,'5etools v2.42.1 · XPHB'),
('2024','Boon of Truesight','{"category":"EB","ability":[{"choose":{"from":["str","dex","con","int","wis","cha"]},"max":30}]}'::jsonb,'[{"level":19}]'::jsonb,'5etools v2.42.1 · XPHB'),
('2024','Defense','{"category":"FS"}'::jsonb,'[{"feature":["Fighting Style"]}]'::jsonb,'5etools v2.42.1 · XPHB'),
('2024','Grappler','{"category":"G","ability":[{"choose":{"from":["str","dex"]}}]}'::jsonb,'[{"level":4,"ability":[{"str":13}]},{"level":4,"ability":[{"dex":13}]}]'::jsonb,'5etools v2.42.1 · XPHB'),
('2024','Great Weapon Fighting','{"category":"FS"}'::jsonb,'[{"feature":["Fighting Style"]}]'::jsonb,'5etools v2.42.1 · XPHB'),
('2024','Magic Initiate','{"category":"O","repeatable":true}'::jsonb,'{}'::jsonb,'5etools v2.42.1 · XPHB'),
('2024','Savage Attacker','{"category":"O"}'::jsonb,'{}'::jsonb,'5etools v2.42.1 · XPHB'),
('2024','Skilled','{"category":"O","repeatable":true}'::jsonb,'{}'::jsonb,'5etools v2.42.1 · XPHB'),
('2024','Two-Weapon Fighting','{"category":"FS"}'::jsonb,'[{"feature":["Fighting Style"]}]'::jsonb,'5etools v2.42.1 · XPHB')
) as v(ruleset_version,name,mechanics,prerequisites,source_reference)
where e.campaign_id is null and e.category='feat' and e.ruleset_version=v.ruleset_version and e.name=v.name
and e.source_id in (select id from public.rules_sources where source_key in ('srd-5-1','srd-5-2-1'));
