-- RLS does not protect against TRUNCATE. The current grants gave anon
-- and authenticated broad structural privileges on every public table.
-- Keep authenticated row-level DML grants intact, but remove all writes
-- from anon and all structural privileges from client roles.
begin;

do $$
declare
  r record;
begin
  for r in
    select c.oid, format('%I.%I', n.nspname, c.relname) as qualified_name
    from pg_class c
    join pg_namespace n on n.oid = c.relnamespace
    where n.nspname = 'public'
      and c.relkind in ('r', 'p')
  loop
    execute format(
      'revoke insert, update, delete, truncate, references, trigger, maintain on table %s from public, anon',
      r.qualified_name
    );
    execute format(
      'revoke truncate, references, trigger, maintain on table %s from authenticated',
      r.qualified_name
    );
  end loop;
end
$$;

-- Secure defaults for tables created by either schema owner.
alter default privileges for role postgres in schema public
  revoke insert, update, delete, truncate, references, trigger, maintain
  on tables from public, anon, authenticated;

alter default privileges for role supabase_admin in schema public
  revoke insert, update, delete, truncate, references, trigger, maintain
  on tables from public, anon, authenticated;

-- Fail the migration if a client role still has a bypass or structural grant.
do $$
begin
  if exists (
    select 1
    from pg_class c
    join pg_namespace n on n.oid = c.relnamespace
    where n.nspname = 'public'
      and c.relkind in ('r', 'p')
      and (
        has_table_privilege('anon', c.oid, 'INSERT')
        or has_table_privilege('anon', c.oid, 'UPDATE')
        or has_table_privilege('anon', c.oid, 'DELETE')
        or has_table_privilege('anon', c.oid, 'TRUNCATE')
        or has_table_privilege('authenticated', c.oid, 'TRUNCATE')
        or has_table_privilege('authenticated', c.oid, 'REFERENCES')
        or has_table_privilege('authenticated', c.oid, 'TRIGGER')
        or has_table_privilege('authenticated', c.oid, 'MAINTAIN')
      )
  ) then
    raise exception 'Possivel client table privileges remain broader than intended';
  end if;

  if not has_table_privilege('authenticated', 'public.listings', 'INSERT')
     or not has_table_privilege('authenticated', 'public.posts', 'INSERT')
     or not has_table_privilege('anon', 'public.profiles', 'SELECT')
     or not has_table_privilege('anon', 'public.listings', 'SELECT') then
    raise exception 'Possivel required client privileges were unexpectedly removed';
  end if;
end
$$;

commit;
