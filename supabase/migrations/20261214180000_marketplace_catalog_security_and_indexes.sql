-- Applied to the isolated DEV Supabase project stdlhlgdmoxzrzliownz.
-- Hardens public Marketplace visibility and adds operational indexes.
create index if not exists marketplace_products_public_lookup_idx
  on public.marketplace_products (moderation_status, category, created_at desc);
create index if not exists marketplace_products_supplier_idx
  on public.marketplace_products (supplier_id, created_at desc);
create index if not exists marketplace_requests_buyer_created_idx
  on public.marketplace_import_requests (buyer_user_id, created_at desc);
create index if not exists marketplace_requests_status_created_idx
  on public.marketplace_import_requests (status, created_at desc);
create index if not exists marketplace_request_events_request_created_idx
  on public.marketplace_request_events (request_id, created_at desc);
create index if not exists automation_event_inbox_status_created_idx
  on public.automation_event_inbox (status, created_at);
create index if not exists automation_tasks_status_schedule_idx
  on public.automation_tasks (status, scheduled_at, created_at);

drop policy if exists marketplace_products_public_read on public.marketplace_products;
create policy marketplace_products_public_read
on public.marketplace_products for select to anon, authenticated
using (
  moderation_status = 'approved'
  and exists (
    select 1 from public.marketplace_suppliers s
    where s.id = marketplace_products.supplier_id
      and s.verification_status = 'approved'
  )
);

create or replace view public.marketplace_public_catalog
with (security_invoker = true)
as
select
  p.id, p.title, p.description, p.category, p.origin_country,
  p.indicative_price, p.price_currency, p.minimum_quantity,
  p.options, p.image_urls, p.availability, p.created_at,
  s.public_name as supplier_name, s.country as supplier_country, s.city as supplier_city
from public.marketplace_products p
join public.marketplace_suppliers s on s.id = p.supplier_id
where p.moderation_status = 'approved'
  and s.verification_status = 'approved';

grant select on public.marketplace_public_catalog to anon, authenticated;

do $$
begin
  if not exists (select 1 from pg_constraint where conname='marketplace_products_price_nonnegative') then
    alter table public.marketplace_products add constraint marketplace_products_price_nonnegative
      check (indicative_price is null or indicative_price >= 0) not valid;
    alter table public.marketplace_products validate constraint marketplace_products_price_nonnegative;
  end if;
  if not exists (select 1 from pg_constraint where conname='marketplace_requests_quote_nonnegative') then
    alter table public.marketplace_import_requests add constraint marketplace_requests_quote_nonnegative
      check ((quoted_total is null or quoted_total >= 0)
        and (service_fee is null or service_fee >= 0)
        and (commission_value is null or commission_value >= 0)
        and (commission_amount is null or commission_amount >= 0)) not valid;
    alter table public.marketplace_import_requests validate constraint marketplace_requests_quote_nonnegative;
  end if;
end $$;
