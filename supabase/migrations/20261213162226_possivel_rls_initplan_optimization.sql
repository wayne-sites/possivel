-- Cache auth.uid() once per statement in RLS expressions instead of
-- recalculating it for every row. This preserves each policy's predicate.
BEGIN;

DO $migration$
DECLARE
  policy_row record;
  statement text;
  using_clause text;
  check_clause text;
BEGIN
  FOR policy_row IN
    SELECT schemaname, tablename, policyname, qual, with_check
    FROM pg_policies
    WHERE schemaname IN ('public', 'storage')
      AND (
        coalesce(qual, '') LIKE '%auth.uid()%'
        OR coalesce(with_check, '') LIKE '%auth.uid()%'
      )
  LOOP
    using_clause := NULL;
    check_clause := NULL;

    IF policy_row.qual IS NOT NULL THEN
      using_clause := replace(policy_row.qual, 'auth.uid()', '(select auth.uid())');
    END IF;

    IF policy_row.with_check IS NOT NULL THEN
      check_clause := replace(policy_row.with_check, 'auth.uid()', '(select auth.uid())');
    END IF;

    statement := format(
      'ALTER POLICY %I ON %I.%I',
      policy_row.policyname,
      policy_row.schemaname,
      policy_row.tablename
    );

    IF using_clause IS NOT NULL THEN
      statement := statement || format(' USING (%s)', using_clause);
    END IF;

    IF check_clause IS NOT NULL THEN
      statement := statement || format(' WITH CHECK (%s)', check_clause);
    END IF;

    EXECUTE statement;
  END LOOP;
END;
$migration$;

-- The policy already targets authenticated; auth.role() is redundant.
ALTER POLICY entitlements_select_authenticated
  ON public.plan_entitlements
  USING (true);

COMMIT;
