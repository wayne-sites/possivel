-- Read-only helpers can use the caller's privileges because their
-- underlying reads are covered by user-scoped or intentionally public RLS.
-- Keep DEFINER only where private-table access or atomic quota writes require it.
BEGIN;

ALTER FUNCTION public.get_effective_plan(uuid) SECURITY INVOKER;
ALTER FUNCTION public.can_use_feature(uuid, text) SECURITY INVOKER;
ALTER FUNCTION public.get_user_entitlements(uuid) SECURITY INVOKER;
ALTER FUNCTION public.check_plan_limit(uuid, text) SECURITY INVOKER;
ALTER FUNCTION public.can_interact_with_post(bigint) SECURITY INVOKER;

COMMIT;
