-- Partners upsert full rows they did not create (e.g. checking an item the
-- partner added). INSERT ... ON CONFLICT DO UPDATE is checked against the
-- INSERT policy's WITH CHECK, so requiring created_by = auth.uid() rejected
-- every such write. Membership in the active partnership is the real rule.
do $$
declare
  t text;
begin
  foreach t in array array['lists','list_items','attachments','categories','funds','transactions','recurring_rules','events'] loop
    execute format('drop policy if exists %I on public.%I', t || '_insert', t);
    execute format(
      'create policy %I on public.%I for insert to authenticated with check (partnership_id in (select public.my_active_partnership_ids()))',
      t || '_insert', t);
  end loop;
end $$;
