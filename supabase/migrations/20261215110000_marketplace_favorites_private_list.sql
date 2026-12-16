-- Private favourites for authenticated Marketplace buyers.
-- Applied only to the isolated DEV project stdlhlgdmoxzrzliownz.
create table if not exists public.marketplace_favorites (
  user_id uuid not null references auth.users(id) on delete cascade,
  product_id uuid not null references public.marketplace_products(id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (user_id, product_id)
);
create index if not exists marketplace_favorites_product_idx
  on public.marketplace_favorites (product_id);
alter table public.marketplace_favorites enable row level security;
drop policy if exists marketplace_favorites_read_own on public.marketplace_favorites;
create policy marketplace_favorites_read_own
  on public.marketplace_favorites for select to authenticated
  using ((select auth.uid()) = user_id);
drop policy if exists marketplace_favorites_insert_own on public.marketplace_favorites;
create policy marketplace_favorites_insert_own
  on public.marketplace_favorites for insert to authenticated
  with check ((select auth.uid()) = user_id);
drop policy if exists marketplace_favorites_delete_own on public.marketplace_favorites;
create policy marketplace_favorites_delete_own
  on public.marketplace_favorites for delete to authenticated
  using ((select auth.uid()) = user_id);
grant select, insert, delete on public.marketplace_favorites to authenticated;
