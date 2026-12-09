-- Restrict direct RPC access to trigger-only functions.
-- PostgreSQL triggers continue to invoke these functions; the application roles
-- do not need EXECUTE privileges through PostgREST.
begin;

revoke execute on function public.cleanup_relationships_after_block()
  from public, anon, authenticated;
revoke execute on function public.enforce_insert_rate_limit()
  from public, anon, authenticated;
revoke execute on function public.handle_new_user()
  from public, anon, authenticated;
revoke execute on function public.notify_comment()
  from public, anon, authenticated;
revoke execute on function public.notify_follow()
  from public, anon, authenticated;
revoke execute on function public.notify_like()
  from public, anon, authenticated;
revoke execute on function public.notify_message()
  from public, anon, authenticated;
revoke execute on function public.update_cause_totals()
  from public, anon, authenticated;

-- This trigger only writes NEW.updated_at using pg_catalog functions.
alter function public.set_updated_at() set search_path = pg_catalog;
revoke execute on function public.set_updated_at()
  from public, anon, authenticated;

commit;
