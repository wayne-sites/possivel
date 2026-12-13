-- Plan and usage RPCs are not public APIs. Keep authenticated and backend
-- access while removing anonymous execution inherited from PUBLIC.
BEGIN;

REVOKE EXECUTE ON FUNCTION public.can_use_feature(uuid, text) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.can_use_feature(uuid, text) TO authenticated, service_role;

REVOKE EXECUTE ON FUNCTION public.check_plan_limit(uuid, text) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.check_plan_limit(uuid, text) TO authenticated, service_role;

REVOKE EXECUTE ON FUNCTION public.consume_daily_feature(text) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.consume_daily_feature(text) TO authenticated, service_role;

REVOKE EXECUTE ON FUNCTION public.get_effective_plan(uuid) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.get_effective_plan(uuid) TO authenticated, service_role;

REVOKE EXECUTE ON FUNCTION public.get_user_entitlements(uuid) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.get_user_entitlements(uuid) TO authenticated, service_role;

COMMIT;
