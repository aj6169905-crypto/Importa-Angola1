-- Prevent suppliers from self-approving their accounts or products.
-- Admin approval remains based on app_metadata.role = 'admin'.

create or replace function public.marketplace_protect_supplier_approval()
returns trigger
language plpgsql
security invoker
set search_path = public
as $$
begin
  if coalesce(auth.jwt() -> 'app_metadata' ->> 'role', '') <> 'admin'
     and (
       new.verification_status is distinct from old.verification_status
       or new.verified_at is distinct from old.verified_at
       or new.verified_by is distinct from old.verified_by
     ) then
    raise exception 'A aprovação do fornecedor só pode ser alterada pela administração.';
  end if;
  return new;
end;
$$;

drop trigger if exists marketplace_protect_supplier_approval_fields on public.marketplace_suppliers;
create trigger marketplace_protect_supplier_approval_fields
before update on public.marketplace_suppliers
for each row execute function public.marketplace_protect_supplier_approval();

drop policy if exists marketplace_suppliers_owner_insert on public.marketplace_suppliers;
create policy marketplace_suppliers_owner_insert
on public.marketplace_suppliers
for insert to authenticated
with check (
  owner_user_id = auth.uid()
  and verification_status = 'pending'
  and verified_at is null
  and verified_by is null
);

create or replace function public.marketplace_protect_product_moderation()
returns trigger
language plpgsql
security invoker
set search_path = public
as $$
begin
  if coalesce(auth.jwt() -> 'app_metadata' ->> 'role', '') <> 'admin'
     and (
       new.moderation_status is distinct from old.moderation_status
       or new.reviewed_at is distinct from old.reviewed_at
       or new.reviewed_by is distinct from old.reviewed_by
     ) then
    raise exception 'A moderação do produto só pode ser alterada pela administração.';
  end if;
  return new;
end;
$$;

drop trigger if exists marketplace_protect_product_moderation_fields on public.marketplace_products;
create trigger marketplace_protect_product_moderation_fields
before update on public.marketplace_products
for each row execute function public.marketplace_protect_product_moderation();