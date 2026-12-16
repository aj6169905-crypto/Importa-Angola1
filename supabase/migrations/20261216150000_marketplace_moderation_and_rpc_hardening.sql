-- Consolidate Marketplace moderation into the existing guard trigger and close callable RPC exposure.
create or replace function public.marketplace_guard_moderation_fields()
returns trigger language plpgsql security invoker
set search_path = pg_catalog, public, auth
as $function$
declare v_admin boolean := coalesce(auth.jwt()->'app_metadata'->>'role','')='admin';
begin
 if not v_admin then
  if tg_op='INSERT' then
   if tg_table_name='marketplace_suppliers' then
    new.verification_status:='pending'; new.verification_notes:=null; new.verified_at:=null; new.verified_by:=null;
   elsif tg_table_name='marketplace_products' then
    if new.moderation_status not in ('draft','pending') then new.moderation_status:='pending'; end if;
    new.moderation_notes:=null; new.reviewed_by:=null; new.reviewed_at:=null;
   end if;
  else
   if tg_table_name='marketplace_suppliers' and (
    new.verification_status is distinct from old.verification_status or new.verification_notes is distinct from old.verification_notes
    or new.verified_at is distinct from old.verified_at or new.verified_by is distinct from old.verified_by
   ) then raise exception 'A verificação do fornecedor só pode ser alterada pela administração.'; end if;
   if tg_table_name='marketplace_products' then
    if new.moderation_notes is distinct from old.moderation_notes or new.reviewed_by is distinct from old.reviewed_by
      or new.reviewed_at is distinct from old.reviewed_at then raise exception 'Os dados de moderação só podem ser alterados pela administração.'; end if;
    if new.moderation_status is distinct from old.moderation_status
      and not ((old.moderation_status='approved' and new.moderation_status='paused') or (old.moderation_status='paused' and new.moderation_status='pending')) then
      raise exception 'Só a administração pode aprovar ou rejeitar produtos. O fornecedor pode pausar ou reactivar para nova revisão.';
    end if;
    if new.title is distinct from old.title or new.description is distinct from old.description or new.category is distinct from old.category
      or new.origin_country is distinct from old.origin_country or new.indicative_price is distinct from old.indicative_price
      or new.price_currency is distinct from old.price_currency or new.minimum_quantity is distinct from old.minimum_quantity
      or new.options is distinct from old.options or new.image_urls is distinct from old.image_urls or new.availability is distinct from old.availability then
      new.moderation_status:='pending'; new.moderation_notes:=null; new.reviewed_at:=null; new.reviewed_by:=null;
    end if;
   end if;
  end if;
 end if;
 if tg_op='UPDATE' then new.updated_at:=now(); end if;
 return new;
end
$function$;
drop trigger if exists marketplace_protect_product_moderation_fields on public.marketplace_products;
drop function if exists public.marketplace_protect_product_moderation();
revoke all on function public.marketplace_enqueue_automation() from public,anon,authenticated;
revoke all on function public.marketplace_guard_moderation_fields() from public,anon,authenticated;
revoke all on function public.marketplace_log_request_status() from public,anon,authenticated;
revoke all on function public.marketplace_prepare_import_request() from public,anon,authenticated;
drop policy if exists automation_cases_admin_all on public.automation_cases;
create policy automation_cases_admin_all on public.automation_cases for all to authenticated
using ((select auth.jwt()->'app_metadata'->>'role')='admin')
with check ((select auth.jwt()->'app_metadata'->>'role')='admin');