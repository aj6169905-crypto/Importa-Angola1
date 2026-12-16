-- Buyers may request only published, available products from verified suppliers.
-- Favourites remain private and can only reference publicly approved products.
drop policy if exists marketplace_requests_buyer_insert on public.marketplace_import_requests;
create policy marketplace_requests_buyer_insert
on public.marketplace_import_requests
for insert to authenticated
with check (
  buyer_user_id = (select auth.uid())
  and status = 'received'
  and exists (
    select 1
    from public.marketplace_products p
    join public.marketplace_suppliers s on s.id = p.supplier_id
    where p.id = marketplace_import_requests.product_id
      and p.moderation_status = 'approved'
      and p.availability <> 'out_of_stock'
      and s.verification_status = 'approved'
  )
);
drop policy if exists marketplace_favorites_insert_own on public.marketplace_favorites;
create policy marketplace_favorites_insert_own
on public.marketplace_favorites
for insert to authenticated
with check (
  user_id = (select auth.uid())
  and exists (
    select 1
    from public.marketplace_products p
    join public.marketplace_suppliers s on s.id = p.supplier_id
    where p.id = marketplace_favorites.product_id
      and p.moderation_status = 'approved'
      and s.verification_status = 'approved'
  )
);
