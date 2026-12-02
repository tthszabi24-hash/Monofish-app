-- MONOFISH initial schema for Supabase (PostgreSQL)
-- Run in Supabase SQL Editor. Review policies before production launch.

create extension if not exists pgcrypto;

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  username text unique,
  display_name text,
  avatar_url text,
  bio text,
  plan text not null default 'free' check (plan in ('free','premium')),
  created_at timestamptz not null default now()
);

create table if not exists public.catches (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  species text not null,
  weight_kg numeric(7,2) not null check (weight_kg > 0),
  length_cm numeric(7,1),
  lake_id uuid,
  lake_name text,
  bait text,
  caught_at timestamptz not null default now(),
  photo_path text,
  notes text,
  is_public boolean not null default false,
  created_at timestamptz not null default now()
);

create table if not exists public.lakes (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  county text,
  settlement text,
  address text,
  description text,
  fish_stock text[],
  rules_url text,
  website_url text,
  ticket_info text,
  bathymetry_url text,
  bathymetry_source text,
  bathymetry_verified_at timestamptz,
  created_at timestamptz not null default now()
);

create table if not exists public.checklists (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  title text not null,
  created_at timestamptz not null default now()
);

create table if not exists public.checklist_items (
  id uuid primary key default gen_random_uuid(),
  checklist_id uuid not null references public.checklists(id) on delete cascade,
  label text not null,
  is_checked boolean not null default false,
  sort_order integer not null default 0
);

create table if not exists public.catch_likes (
  user_id uuid not null references auth.users(id) on delete cascade,
  catch_id uuid not null references public.catches(id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (user_id, catch_id)
);

create table if not exists public.catch_comments (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  catch_id uuid not null references public.catches(id) on delete cascade,
  body text not null check (char_length(body) between 1 and 1000),
  created_at timestamptz not null default now()
);

create index if not exists catches_user_date_idx on public.catches(user_id, caught_at desc);
create index if not exists catches_public_date_idx on public.catches(is_public, caught_at desc);
create index if not exists lakes_county_name_idx on public.lakes(county, name);
create index if not exists comments_catch_date_idx on public.catch_comments(catch_id, created_at);

-- Create profile automatically when a new Auth user registers.
create or replace function public.handle_new_user()
returns trigger language plpgsql security definer set search_path = ''
as $$
begin
  insert into public.profiles (id, display_name, avatar_url)
  values (
    new.id,
    coalesce(new.raw_user_meta_data ->> 'full_name', new.raw_user_meta_data ->> 'name'),
    new.raw_user_meta_data ->> 'avatar_url'
  )
  on conflict (id) do nothing;
  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
after insert on auth.users
for each row execute procedure public.handle_new_user();

alter table public.profiles enable row level security;
alter table public.catches enable row level security;
alter table public.lakes enable row level security;
alter table public.checklists enable row level security;
alter table public.checklist_items enable row level security;
alter table public.catch_likes enable row level security;
alter table public.catch_comments enable row level security;

create policy "Profiles are viewable by everyone"
on public.profiles for select using (true);
create policy "Users update own profile"
on public.profiles for update using (auth.uid() = id) with check (auth.uid() = id);

-- Prevent clients from granting themselves Premium by editing their profile row.
create or replace function public.prevent_client_plan_change()
returns trigger language plpgsql security definer set search_path = ''
as $$
begin
  if auth.role() <> 'service_role' and new.plan is distinct from old.plan then
    raise exception 'Plan changes must be performed by the trusted purchase backend';
  end if;
  return new;
end;
$$;

drop trigger if exists prevent_profile_plan_change on public.profiles;
create trigger prevent_profile_plan_change
before update on public.profiles
for each row execute function public.prevent_client_plan_change();

create policy "Users see own catches and public catches"
on public.catches for select using (auth.uid() = user_id or is_public = true);
create policy "Users create own catches"
on public.catches for insert with check (auth.uid() = user_id);
create policy "Users update own catches"
on public.catches for update using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy "Users delete own catches"
on public.catches for delete using (auth.uid() = user_id);

create policy "Lakes are public"
on public.lakes for select using (true);

create policy "Users manage own checklists"
on public.checklists for all using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy "Checklist items follow owned checklist"
on public.checklist_items for all
using (exists (select 1 from public.checklists c where c.id = checklist_id and c.user_id = auth.uid()))
with check (exists (select 1 from public.checklists c where c.id = checklist_id and c.user_id = auth.uid()));

create policy "Likes visible to authenticated users"
on public.catch_likes for select to authenticated using (true);
create policy "Users add own likes"
on public.catch_likes for insert to authenticated with check (
  auth.uid() = user_id and exists (
    select 1 from public.catches c where c.id = catch_id
      and (c.is_public = true or c.user_id = auth.uid())
  )
);
create policy "Users remove own likes"
on public.catch_likes for delete to authenticated using (auth.uid() = user_id);

create policy "Comments visible on public or own catches"
on public.catch_comments for select using (
  exists (select 1 from public.catches c where c.id = catch_id and (c.is_public = true or c.user_id = auth.uid()))
);
create policy "Users add own comments"
on public.catch_comments for insert to authenticated with check (
  auth.uid() = user_id and exists (
    select 1 from public.catches c where c.id = catch_id
      and (c.is_public = true or c.user_id = auth.uid())
  )
);
create policy "Users delete own comments"
on public.catch_comments for delete using (auth.uid() = user_id);

-- Storage buckets to create in Supabase Dashboard:
-- catch-photos (private or public according to product decision)
-- avatars (public profile images)
-- Add storage policies so a user can upload only to a folder named with their auth.uid().
