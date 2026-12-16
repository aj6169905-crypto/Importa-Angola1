-- RLS WITH CHECK runs after BEFORE ROW triggers; consume the invitation after a successful insert.
drop trigger if exists marketplace_require_supplier_invite on public.marketplace_suppliers;
create trigger marketplace_require_supplier_invite
after insert on public.marketplace_suppliers
for each row execute function private.consume_marketplace_supplier_invite();