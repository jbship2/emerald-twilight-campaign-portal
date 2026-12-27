-- Roll back only the additive creature module. This deletes creature-module records.
drop schema if exists creature_compendium cascade;
