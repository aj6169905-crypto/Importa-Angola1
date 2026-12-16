-- Supplier access is invitation-only; moderation and store ownership remain protected.
create schema if not exists private;
revoke all on schema private from public, anon, authenticated;
create table if not exists public.marketplace_supplier_invites (
 id uuid primary key default gen_random_uuid(),
 email text not null,
 status text not null default 'pending' check (status in ('pending','accepted','revoked','expired')),
 invited_by uuid not null references auth.users(id),
 accepted_user_id uuid references auth.users(id),
 notes text,
 created_at timestamptz not null default now(),
 expires_at timestamptz not null default (now() + interval '14 days'),
 accepted_at timestamptz,
 constraint marketplace_supplier_invites_email_lower check (email = lower(btrim(email)))
);
create unique index if not exists marketplace_supplier_invites_one_pending_email on public.marketplace_supplier_invites(email) where status='pending';
create index if not exists marketplace_supplier_invites_status_created on public.marketplace_supplier_invites(status,created_at desc);
alter table public.marketplace_supplier_invites enable row level security;
revoke all on public.marketplace_supplier_invites from anon;
grant select,insert,update on public.marketplace_supplier_invites to authenticated;
drop policy if exists marketplace_supplier_invites_admin_all on public.marketplace_supplier_invites;
create policy marketplace_supplier_invites_admin_all on public.marketplace_supplier_invites for all to authenticated using ((auth.jwt()->'app_metadata'->>'role')='admin') with check ((auth.jwt()->'app_metadata'->>'role')='admin');
drop policy if exists marketplace_supplier_invites_read_own on public.marketplace_supplier_invites;
create policy marketplace_supplier_invites_read_own on public.marketplace_supplier_invites for select to authenticated using (email=lower(coalesce(auth.jwt()->>'email','')));
create or replace function private.consume_marketplace_supplier_invite()
returns trigger language plpgsql security definer set search_path = '' as $$
declare v_email text; v_invite_id uuid;
begin
 v_email := lower(coalesce(auth.jwt()->>'email',''));
 if v_email = '' or v_email <> lower(coalesce(new.contact_email,'')) then raise exception 'O email de contacto deve corresponder ao email autenticado.'; end if;
 update public.marketplace_supplier_invites set status='accepted',accepted_user_id=auth.uid(),accepted_at=now()
 where email=v_email and status='pending' and expires_at>now() returning id into v_invite_id;
 if v_invite_id is null then raise exception 'Não existe um convite válido para este endereço de email. Contacta a equipa Importa Angola.'; end if;
 return new;
end; $$;
revoke all on function private.consume_marketplace_supplier_invite() from public,anon,authenticated;
drop trigger if exists marketplace_require_supplier_invite on public.marketplace_suppliers;
create trigger marketplace_require_supplier_invite before insert on public.marketplace_suppliers for each row execute function private.consume_marketplace_supplier_invite();
drop policy if exists marketplace_suppliers_owner_insert on public.marketplace_suppliers;
create policy marketplace_suppliers_owner_insert on public.marketplace_suppliers for insert to authenticated with check (
 owner_user_id=auth.uid() and verification_status='pending' and verified_at is null and verified_by is null
 and lower(coalesce(contact_email,''))=lower(coalesce(auth.jwt()->>'email',''))
 and exists(select 1 from public.marketplace_supplier_invites i where i.email=lower(coalesce(auth.jwt()->>'email','')) and i.status='pending' and i.expires_at>now())
);
create or replace function public.marketplace_protect_product_moderation()
returns trigger language plpgsql security invoker set search_path=public as $$
begin
 if coalesce(auth.jwt()->'app_metadata'->>'role','') <> 'admin' then
  if new.reviewed_at is distinct from old.reviewed_at or new.reviewed_by is distinct from old.reviewed_by then raise exception 'Os dados de moderação só podem ser alterados pela administração.'; end if;
  if new.moderation_status is distinct from old.moderation_status and not ((old.moderation_status='approved' and new.moderation_status='paused') or (old.moderation_status='paused' and new.moderation_status='pending')) then
   raise exception 'Só a administração pode aprovar ou rejeitar produtos. O fornecedor pode pausar ou reactivar para nova revisão.';
  end if;
  if new.title is distinct from old.title or new.description is distinct from old.description or new.category is distinct from old.category
   or new.origin_country is distinct from old.origin_country or new.indicative_price is distinct from old.indicative_price
   or new.price_currency is distinct from old.price_currency or new.minimum_quantity is distinct from old.minimum_quantity
   or new.options is distinct from old.options or new.image_urls is distinct from old.image_urls or new.availability is distinct from old.availability then
   new.moderation_status:='pending'; new.reviewed_at:=null; new.reviewed_by:=null;
  end if;
 end if; return new;
end; $$;
drop policy if exists marketplace_products_owner_delete on public.marketplace_products;
create policy marketplace_products_owner_delete on public.marketplace_products for delete to authenticated using (
 exists(select 1 from public.marketplace_suppliers s where s.id=marketplace_products.supplier_id and s.owner_user_id=auth.uid())
 and not exists(select 1 from public.marketplace_import_requests r where r.product_id=marketplace_products.id)
);
