begin;

create or replace function public.get_effective_plan(p_user_id uuid default auth.uid())
returns text
language plpgsql
stable
security definer
set search_path = ''
as $function$
declare
  v_user uuid := coalesce(p_user_id, auth.uid());
begin
  if auth.uid() is not null and v_user is distinct from auth.uid() then
    raise exception 'not_authorized' using errcode = '42501';
  end if;

  return coalesce((
    select s.plan
    from public.subscriptions s
    where s.user_id = v_user
      and s.status in ('active', 'grace_period')
      and (s.current_period_end is null or s.current_period_end > now())
    order by s.created_at desc
    limit 1
  ), 'free');
end;
$function$;

create or replace function public.can_use_feature(p_user_id uuid, p_feature_key text)
returns boolean
language plpgsql
stable
security definer
set search_path = ''
as $function$
declare
  v_user uuid := coalesce(p_user_id, auth.uid());
begin
  if auth.uid() is not null and v_user is distinct from auth.uid() then
    raise exception 'not_authorized' using errcode = '42501';
  end if;

  return coalesce((
    select pe.enabled
    from public.plan_entitlements pe
    where pe.plan = public.get_effective_plan(v_user)
      and pe.feature_key = p_feature_key
  ), false);
end;
$function$;

create or replace function public.get_user_entitlements(p_user_id uuid default auth.uid())
returns table(feature_key text, enabled boolean, numeric_limit numeric)
language plpgsql
stable
security definer
set search_path = ''
as $function$
declare
  v_user uuid := coalesce(p_user_id, auth.uid());
begin
  if auth.uid() is not null and v_user is distinct from auth.uid() then
    raise exception 'not_authorized' using errcode = '42501';
  end if;

  return query
  select pe.feature_key, pe.enabled, pe.numeric_limit
  from public.plan_entitlements pe
  where pe.plan = public.get_effective_plan(v_user);
end;
$function$;

create or replace function public.check_plan_limit(p_user_id uuid, p_feature_key text)
returns boolean
language plpgsql
stable
security definer
set search_path = ''
as $function$
declare
  v_user uuid := coalesce(p_user_id, auth.uid());
  v_limit numeric;
  v_usage numeric;
begin
  if auth.uid() is not null and v_user is distinct from auth.uid() then
    raise exception 'not_authorized' using errcode = '42501';
  end if;

  select pe.numeric_limit into v_limit
  from public.plan_entitlements pe
  where pe.plan = public.get_effective_plan(v_user)
    and pe.feature_key = p_feature_key;

  if v_limit is null then
    return public.can_use_feature(v_user, p_feature_key);
  end if;

  if p_feature_key = 'active_listings' then
    select count(*) into v_usage
    from public.listings
    where seller_id = v_user and status = 'active';
  else
    select coalesce(sum(uc.usage), 0) into v_usage
    from public.usage_counters uc
    where uc.user_id = v_user and uc.feature_key = p_feature_key;
  end if;

  return v_usage < v_limit;
end;
$function$;

create or replace function public.is_blocked_pair(p_user_a uuid, p_user_b uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $function$
  select case
    when p_user_a is null
      or p_user_b is null
      or p_user_a = p_user_b
      or auth.uid() is null
      or (p_user_a is distinct from auth.uid() and p_user_b is distinct from auth.uid())
      then false
    else exists (
      select 1
      from public.user_blocks b
      where (b.blocker_id = p_user_a and b.blocked_id = p_user_b)
         or (b.blocker_id = p_user_b and b.blocked_id = p_user_a)
    )
  end;
$function$;

alter function public.can_interact_with_post(bigint) set search_path = '';
alter function public.consume_daily_feature(text) set search_path = '';

commit;
