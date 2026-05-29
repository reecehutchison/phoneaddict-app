-- =========================================================
-- ELMSPROUT — Supabase schema v1
-- =========================================================
-- Run this in the Supabase SQL Editor after creating the project.
-- Idempotent: safe to re-run during development.
-- =========================================================

-- 1. UTILITY: updated_at trigger
create or replace function public.set_updated_at()
returns trigger language plpgsql as $$
begin
  new.updated_at := now();
  return new;
end;
$$;

-- =========================================================
-- 2. PROFILES — one row per user
-- =========================================================
create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  apple_email text,
  display_name text,
  pledge_name text,
  plant_name text,
  plant_species text default 'tree',           -- v2 forward-compat
  timezone text default 'UTC',
  onboarding_completed_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

drop trigger if exists profiles_updated_at on public.profiles;
create trigger profiles_updated_at
  before update on public.profiles
  for each row execute function public.set_updated_at();

alter table public.profiles enable row level security;

drop policy if exists "profiles_self_select" on public.profiles;
create policy "profiles_self_select" on public.profiles
  for select to authenticated
  using ((select auth.uid()) = id);

drop policy if exists "profiles_self_insert" on public.profiles;
create policy "profiles_self_insert" on public.profiles
  for insert to authenticated
  with check ((select auth.uid()) = id);

drop policy if exists "profiles_self_update" on public.profiles;
create policy "profiles_self_update" on public.profiles
  for update to authenticated
  using ((select auth.uid()) = id)
  with check ((select auth.uid()) = id);

-- Auto-create profile on auth.users insert
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer set search_path = public as $$
begin
  insert into public.profiles (id, apple_email, display_name)
  values (
    new.id,
    new.email,
    new.raw_user_meta_data->>'full_name'
  )
  on conflict (id) do nothing;
  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

-- =========================================================
-- 3. QUIT_STATE — current streak snapshot, one row per user
-- =========================================================
create table if not exists public.quit_state (
  user_id uuid primary key references public.profiles(id) on delete cascade,
  quit_start_date timestamptz not null default now(),
  line_mode text not null check (line_mode in ('hard','surface','limit')),
  goal text check (goal in ('quit_forever','thirty_days','cut_down')),
  daily_limit_minutes int,
  daily_scroll_minutes int,                    -- baseline before quitting
  urges_resisted int not null default 0,
  relapse_count int not null default 0,
  last_relapse_date timestamptz,
  last_relapse_streak_days int,
  last_pledge_date timestamptz,
  pledge_signed_date timestamptz,
  pledge_streak_days int not null default 0,
  trial_started_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

drop trigger if exists quit_state_updated_at on public.quit_state;
create trigger quit_state_updated_at
  before update on public.quit_state
  for each row execute function public.set_updated_at();

alter table public.quit_state enable row level security;

drop policy if exists "quit_state_self_all" on public.quit_state;
create policy "quit_state_self_all" on public.quit_state
  for all to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

-- =========================================================
-- 4. ONBOARDING_ANSWERS — JSONB-heavy blob
-- =========================================================
create table if not exists public.onboarding_answers (
  user_id uuid primary key references public.profiles(id) on delete cascade,
  gender text,
  age int,
  platforms jsonb not null default '[]'::jsonb,
  how_long_hooked text,
  motivations jsonb not null default '[]'::jsonb,
  clinical_criteria jsonb not null default '[]'::jsonb,
  reasons jsonb not null default '[]'::jsonb,
  implementation_intentions jsonb not null default '[]'::jsonb,
  pledge_accepted boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

drop trigger if exists onboarding_answers_updated_at on public.onboarding_answers;
create trigger onboarding_answers_updated_at
  before update on public.onboarding_answers
  for each row execute function public.set_updated_at();

alter table public.onboarding_answers enable row level security;

drop policy if exists "onboarding_self_all" on public.onboarding_answers;
create policy "onboarding_self_all" on public.onboarding_answers
  for all to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

-- =========================================================
-- 5. RELAPSE_EVENTS — append-only event log
-- =========================================================
create table if not exists public.relapse_events (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  occurred_at timestamptz not null default now(),
  trigger text,
  reflection text,
  streak_days_broken int,
  deleted_at timestamptz,
  created_at timestamptz not null default now()
);

create index if not exists relapse_events_user_time_idx
  on public.relapse_events(user_id, occurred_at desc);

alter table public.relapse_events enable row level security;

drop policy if exists "relapse_events_self_select" on public.relapse_events;
create policy "relapse_events_self_select" on public.relapse_events
  for select to authenticated using ((select auth.uid()) = user_id);

drop policy if exists "relapse_events_self_insert" on public.relapse_events;
create policy "relapse_events_self_insert" on public.relapse_events
  for insert to authenticated with check ((select auth.uid()) = user_id);

drop policy if exists "relapse_events_self_update" on public.relapse_events;
create policy "relapse_events_self_update" on public.relapse_events
  for update to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

-- =========================================================
-- 6. URGE_EVENTS — append-only event log
-- =========================================================
create table if not exists public.urge_events (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  logged_at timestamptz not null default now(),
  halt text,
  tool text,
  rating smallint check (rating between 1 and 5),
  deleted_at timestamptz,
  created_at timestamptz not null default now()
);

create index if not exists urge_events_user_time_idx
  on public.urge_events(user_id, logged_at desc);

alter table public.urge_events enable row level security;

drop policy if exists "urge_events_self_select" on public.urge_events;
create policy "urge_events_self_select" on public.urge_events
  for select to authenticated using ((select auth.uid()) = user_id);

drop policy if exists "urge_events_self_insert" on public.urge_events;
create policy "urge_events_self_insert" on public.urge_events
  for insert to authenticated with check ((select auth.uid()) = user_id);

drop policy if exists "urge_events_self_update" on public.urge_events;
create policy "urge_events_self_update" on public.urge_events
  for update to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

-- =========================================================
-- 7. MOOD_EVENTS — append-only event log
-- =========================================================
create table if not exists public.mood_events (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  logged_at timestamptz not null default now(),
  rating smallint not null check (rating between 1 and 5),
  streak_day int,
  deleted_at timestamptz,
  created_at timestamptz not null default now()
);

create index if not exists mood_events_user_time_idx
  on public.mood_events(user_id, logged_at desc);

alter table public.mood_events enable row level security;

drop policy if exists "mood_events_self_select" on public.mood_events;
create policy "mood_events_self_select" on public.mood_events
  for select to authenticated using ((select auth.uid()) = user_id);

drop policy if exists "mood_events_self_insert" on public.mood_events;
create policy "mood_events_self_insert" on public.mood_events
  for insert to authenticated with check ((select auth.uid()) = user_id);

drop policy if exists "mood_events_self_update" on public.mood_events;
create policy "mood_events_self_update" on public.mood_events
  for update to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

-- =========================================================
-- 8. MILESTONE_UNLOCKS — composite PK
-- =========================================================
create table if not exists public.milestone_unlocks (
  user_id uuid not null references public.profiles(id) on delete cascade,
  milestone_key text not null,                  -- e.g. 'day_7', 'first_urge_logged'
  unlocked_at timestamptz not null default now(),
  primary key (user_id, milestone_key)
);

alter table public.milestone_unlocks enable row level security;

drop policy if exists "milestones_self_select" on public.milestone_unlocks;
create policy "milestones_self_select" on public.milestone_unlocks
  for select to authenticated using ((select auth.uid()) = user_id);

drop policy if exists "milestones_self_insert" on public.milestone_unlocks;
create policy "milestones_self_insert" on public.milestone_unlocks
  for insert to authenticated with check ((select auth.uid()) = user_id);

-- =========================================================
-- 9. READ_ARTICLES — composite PK
-- =========================================================
create table if not exists public.read_articles (
  user_id uuid not null references public.profiles(id) on delete cascade,
  article_key text not null,
  read_at timestamptz not null default now(),
  primary key (user_id, article_key)
);

alter table public.read_articles enable row level security;

drop policy if exists "read_articles_self_select" on public.read_articles;
create policy "read_articles_self_select" on public.read_articles
  for select to authenticated using ((select auth.uid()) = user_id);

drop policy if exists "read_articles_self_insert" on public.read_articles;
create policy "read_articles_self_insert" on public.read_articles
  for insert to authenticated with check ((select auth.uid()) = user_id);

-- =========================================================
-- 10. SUBSCRIPTIONS — RC mirror (table only; webhook in v1.1)
-- =========================================================
create table if not exists public.subscriptions (
  user_id uuid primary key references public.profiles(id) on delete cascade,
  rc_app_user_id text,
  entitlement text,
  is_active boolean not null default false,
  product_id text,
  period_type text,
  expires_at timestamptz,
  raw jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

drop trigger if exists subscriptions_updated_at on public.subscriptions;
create trigger subscriptions_updated_at
  before update on public.subscriptions
  for each row execute function public.set_updated_at();

alter table public.subscriptions enable row level security;

-- Read-only for users; writes via service_role only (webhook in v1.1).
drop policy if exists "subscriptions_self_select" on public.subscriptions;
create policy "subscriptions_self_select" on public.subscriptions
  for select to authenticated using ((select auth.uid()) = user_id);

-- =========================================================
-- 11. GRANTS — expose tables to the Data API
-- Required because "Automatically expose new tables" is OFF
-- on this project. RLS still enforces per-row access.
--
-- Append-only event tables (relapse/urge/mood) get no DELETE — they
-- soft-delete via `deleted_at`. Lookup tables (milestone_unlocks,
-- read_articles) are append-only by design — no UPDATE/DELETE.
-- =========================================================
grant usage on schema public to authenticated;
grant select, insert, update, delete on
  public.profiles,
  public.quit_state,
  public.onboarding_answers,
  public.subscriptions
to authenticated;
grant select, insert, update on
  public.relapse_events,
  public.urge_events,
  public.mood_events
to authenticated;
grant select, insert on
  public.milestone_unlocks,
  public.read_articles
to authenticated;

-- =========================================================
-- DONE
-- =========================================================
