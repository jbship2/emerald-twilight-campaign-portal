# Campaign Portal

A campaign hub for tabletop roleplaying campaigns, inspired by the best parts of campaign wiki sites. The project is being built to bring campaign pages, session logs, scheduling, characters, maps, forums, and GM tools together.

## Current starter

The public starter is generic and contains no private campaign notes or imported Notion content. Supabase schema for campaign data is in `supabase/SCHEMA_BLUEPRINT.sql`.

## Planned features

- Campaign home, wiki, and searchable world pages
- Adventure logs and session calendar with RSVP
- Character directory
- Interactive maps with linked markers
- Forums and campaign files
- Native generators for names, encounters, loot, NPCs, and locations
- GM and player views, with private notes protected by Supabase row-level security

## Local preview

Open `index.html` in a browser. Supabase client setup and sign-in are the next integration steps. Never commit a service role key or private campaign export.

## Data and privacy

This repository is public. Keep campaign-specific notes, personal player data, secrets, and local environment files out of commits. Use environment variables for public client configuration and Supabase RLS for access control.
