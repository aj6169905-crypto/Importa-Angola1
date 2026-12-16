create table if not exists public.team_members (
  user_id uuid primary key references auth.users(id) on delete cascade,
  display_name text not null,
  email text not null,
  role_key text not null check (role_key in ('assistant','logistics_manager','content_editor','product_moderator','supplier_manager','customer_support','finance_manager','academy_coordinator','marketing_manager','operations_manager')),
  permissions text[] not null default '{}',
  status text not null default 'active' check (status in ('active','suspended')),
  notes text,
  assigned_by uuid not null references auth.users(id),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create index if not exists team_members_role_status_idx on public.team_members(role_key,status);
alter table public.team_members enable row level security;
grant select,insert,update,delete on public.team_members to authenticated;
drop policy if exists team_members_admin_all on public.team_members;
create policy team_members_admin_all on public.team_members for all to authenticated
using ((select auth.jwt()->'app_metadata'->>'role')='admin')
with check ((select auth.jwt()->'app_metadata'->>'role')='admin');
drop policy if exists team_members_self_read on public.team_members;
create policy team_members_self_read on public.team_members for select to authenticated
using (user_id=(select auth.uid()));

create or replace function private.has_team_permission(p_permission text)
returns boolean language sql stable security definer set search_path = public, auth
as $$
  select coalesce((select auth.jwt()->'app_metadata'->>'role')='admin',false)
  or exists (select 1 from public.team_members tm where tm.user_id=(select auth.uid()) and tm.status='active' and p_permission=any(tm.permissions));
$$;
revoke all on function private.has_team_permission(text) from public, anon;
grant usage on schema private to authenticated;
grant execute on function private.has_team_permission(text) to authenticated;

create or replace function public.team_access_check()
returns jsonb language sql stable security invoker set search_path = public, auth
as $$
  select case
    when coalesce((select auth.jwt()->'app_metadata'->>'role')='admin',false)
      then jsonb_build_object('allowed',true,'is_admin',true,'role_key','admin','permissions',jsonb_build_array('*'))
    when exists (select 1 from public.team_members tm where tm.user_id=(select auth.uid()) and tm.status='active')
      then (select jsonb_build_object('allowed',true,'is_admin',false,'role_key',tm.role_key,'display_name',tm.display_name,'permissions',to_jsonb(tm.permissions)) from public.team_members tm where tm.user_id=(select auth.uid()) and tm.status='active')
    else jsonb_build_object('allowed',false,'is_admin',false,'permissions','[]'::jsonb)
  end;
$$;
grant execute on function public.team_access_check() to authenticated;

alter table public.marketplace_supplier_invites enable row level security;
drop policy if exists marketplace_supplier_invites_team_create on public.marketplace_supplier_invites;
create policy marketplace_supplier_invites_team_create on public.marketplace_supplier_invites for insert to authenticated with check (private.has_team_permission('suppliers.invite'));
drop policy if exists marketplace_supplier_invites_team_update on public.marketplace_supplier_invites;
create policy marketplace_supplier_invites_team_update on public.marketplace_supplier_invites for update to authenticated using (private.has_team_permission('suppliers.invite')) with check (private.has_team_permission('suppliers.invite'));
drop policy if exists marketplace_supplier_invites_team_read on public.marketplace_supplier_invites;
create policy marketplace_supplier_invites_team_read on public.marketplace_supplier_invites for select to authenticated using (private.has_team_permission('suppliers.invite'));

drop policy if exists marketplace_suppliers_team_read on public.marketplace_suppliers;
create policy marketplace_suppliers_team_read on public.marketplace_suppliers for select to authenticated using (private.has_team_permission('suppliers.read'));
drop policy if exists marketplace_products_team_read on public.marketplace_products;
create policy marketplace_products_team_read on public.marketplace_products for select to authenticated using (private.has_team_permission('products.read'));
drop policy if exists marketplace_requests_team_read on public.marketplace_import_requests;
create policy marketplace_requests_team_read on public.marketplace_import_requests for select to authenticated using (private.has_team_permission('orders.read'));
drop policy if exists automation_inbox_team_read on public.automation_event_inbox;
create policy automation_inbox_team_read on public.automation_event_inbox for select to authenticated using (private.has_team_permission('automation.read'));
drop policy if exists automation_tasks_team_read on public.automation_tasks;
create policy automation_tasks_team_read on public.automation_tasks for select to authenticated using (private.has_team_permission('automation.read'));
drop policy if exists automation_executions_team_read on public.automation_executions;
create policy automation_executions_team_read on public.automation_executions for select to authenticated using (private.has_team_permission('automation.read'));
drop policy if exists automation_logs_team_read on public.automation_logs;
create policy automation_logs_team_read on public.automation_logs for select to authenticated using (private.has_team_permission('automation.read'));
