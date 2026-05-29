-- =========================================================
-- ELMSPROUT — Security hardening v1.1
-- =========================================================
-- Run AFTER schema.sql. Idempotent — safe to re-run.
-- =========================================================

-- 1. DEFAULT auth.uid() on user_id columns so client never sends them
alter table public.profiles            alter column id      set default auth.uid();
alter table public.quit_state          alter column user_id set default auth.uid();
alter table public.onboarding_answers  alter column user_id set default auth.uid();
alter table public.relapse_events      alter column user_id set default auth.uid();
alter table public.urge_events         alter column user_id set default auth.uid();
alter table public.mood_events         alter column user_id set default auth.uid();
alter table public.milestone_unlocks   alter column user_id set default auth.uid();
alter table public.read_articles       alter column user_id set default auth.uid();
alter table public.subscriptions       alter column user_id set default auth.uid();

-- 2. Self-delete RPC for GDPR right-to-erasure
create or replace function public.delete_my_account()
returns void
language plpgsql
security definer
-- Empty search_path forces all references to be schema-qualified
-- (auth.users, public.profiles) — eliminates search_path injection.
set search_path = ''
as $$
declare
  uid uuid := auth.uid();
begin
  if uid is null then
    raise exception 'not authenticated';
  end if;
  delete from auth.users where id = uid;
end;
$$;

grant execute on function public.delete_my_account() to authenticated;

-- 3. Sanity check: verify RLS enabled on every public table
-- (Run manually after migrations to spot misses)
-- select relname, relrowsecurity from pg_class
--   join pg_namespace on pg_namespace.oid = pg_class.relnamespace
--   where nspname='public' and relkind='r';
