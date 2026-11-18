-- Oboje Plus: one subscription covers both partners, so the entitlement
-- lives on the partnership. Additive and idempotent.
--
-- There is deliberately no client write path: partnerships has no
-- insert/update policy (see 20260911000200_rls.sql) and the existing
-- security-definer RPCs never touch these columns. They will be set by a
-- RevenueCat webhook (service role) later; see supabase/functions/README.md.
--   plus_until  -> when the entitlement ends (null = never had Plus)
--   plus_source -> which store granted it, or a promo grant

alter table public.partnerships
  add column if not exists plus_until timestamptz null,
  add column if not exists plus_source text null;

do $$
begin
  if not exists (
    select 1 from pg_constraint
    where conname = 'partnerships_plus_source_check'
      and conrelid = 'public.partnerships'::regclass
  ) then
    alter table public.partnerships
      add constraint partnerships_plus_source_check
      check (plus_source is null
             or plus_source in ('app_store', 'play_store', 'promo'));
  end if;
end
$$;
