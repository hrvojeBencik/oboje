-- Who ticked a list item. Nullable: unchecked items, and items ticked by
-- clients that predate this column, have none. Deliberately no foreign
-- key to auth.users, like created_by after 20260917000100_delete_account:
-- the id becomes an opaque author id once an account is deleted.
--
-- No RLS change: list_items_select / list_items_update are scoped by
-- partnership_id only, so the new column is covered by them as is.
alter table public.list_items
  add column if not exists checked_by uuid;
