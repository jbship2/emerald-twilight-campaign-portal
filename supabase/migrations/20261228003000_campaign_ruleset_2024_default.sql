alter table public.campaigns add column if not exists ruleset_version text not null default '2024';
alter table public.campaigns add column if not exists allow_2014_compatibility boolean not null default true;
alter table public.campaigns add constraint campaigns_ruleset_version_check check (ruleset_version in ('2014','2024'));
comment on column public.campaigns.ruleset_version is 'Primary campaign ruleset. New character builds default to this edition.';
comment on column public.campaigns.allow_2014_compatibility is 'Allows GM-approved legacy 2014 material in this 2024-first campaign.';
