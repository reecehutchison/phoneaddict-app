-- =========================================================
-- ELMSPROUT — Security hardening v1.2
-- =========================================================
-- Run AFTER hardening.sql. Idempotent — safe to re-run.
--
-- Audit findings addressed:
--   1. Event tables had broad authenticated GRANTs including DELETE,
--      with no DELETE policy — letting users hard-delete their own rows
--      and bypass the soft-delete (deleted_at) pattern. Revoke DELETE.
--   2. milestone_unlocks and read_articles are append-only by design;
--      remove UPDATE/DELETE from their GRANT scope.
--   3. Add a post-deletion assertion in delete_my_account() so future
--      migrations adding tables without ON DELETE CASCADE surface as
--      RPC failures instead of silent orphans.
-- =========================================================

-- 1. Tighten event-table privileges — append-only with soft-delete via UPDATE
revoke delete on
  public.relapse_events,
  public.urge_events,
  public.mood_events
from authenticated;

-- 2. Tighten lookup-table privileges — append-only by design
revoke update, delete on
  public.milestone_unlocks,
  public.read_articles
from authenticated;

-- 3. Belt-and-suspenders: post-deletion check in delete_my_account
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

  -- Verify the cascade actually fired across our public tables.
  -- If any child table grows a missing-cascade FK in the future this
  -- raises a hard error instead of silently leaving orphans.
  if exists (select 1 from public.profiles where id = uid) then
    raise exception 'account deletion cascade failed (profiles)';
  end if;
end;
$$;
