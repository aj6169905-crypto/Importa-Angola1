drop policy if exists marketplace_suppliers_team_read on public.marketplace_suppliers;
drop policy if exists marketplace_products_team_read on public.marketplace_products;
drop policy if exists marketplace_requests_team_read on public.marketplace_import_requests;
drop policy if exists automation_inbox_team_read on public.automation_event_inbox;
drop policy if exists automation_tasks_team_read on public.automation_tasks;
drop policy if exists automation_executions_team_read on public.automation_executions;
drop policy if exists automation_logs_team_read on public.automation_logs;

create or replace function public.team_workspace_data()
returns jsonb language plpgsql stable security definer
set search_path=public,private,auth
as $$
declare
 v_uid uuid:=auth.uid();v_permissions text[];v_data jsonb:='{}'::jsonb;
 v_orders jsonb;v_suppliers jsonb;v_products jsonb;v_events jsonb;v_count bigint;
begin
 select permissions into v_permissions from public.team_members where user_id=v_uid and status='active';
 if not found then raise exception 'Acesso de colaborador não autorizado.';end if;
 if 'orders.read'=any(v_permissions) then
  select count(*) into v_count from public.marketplace_import_requests;
  select coalesce(jsonb_agg(jsonb_build_object('id',r.id,'request_code',r.request_code,'status',r.status,'quantity',r.quantity,'destination_province',r.destination_province,'destination_city',r.destination_city,'created_at',r.created_at,'product_title',p.title) order by r.created_at desc),'[]'::jsonb)
  into v_orders from (select * from public.marketplace_import_requests order by created_at desc limit 10) r left join public.marketplace_products p on p.id=r.product_id;
  v_data:=v_data||jsonb_build_object('orders',jsonb_build_object('count',v_count,'items',coalesce(v_orders,'[]'::jsonb)));
 end if;
 if 'suppliers.read'=any(v_permissions) then
  select count(*) into v_count from public.marketplace_suppliers;
  if 'suppliers.contact.read'=any(v_permissions) then
   select coalesce(jsonb_agg(jsonb_build_object('id',s.id,'public_name',s.public_name,'country',s.country,'city',s.city,'verification_status',s.verification_status,'created_at',s.created_at,'contact_name',s.contact_name,'contact_email',s.contact_email,'contact_phone',s.contact_phone) order by s.created_at desc),'[]'::jsonb) into v_suppliers from (select * from public.marketplace_suppliers order by created_at desc limit 10) s;
  else
   select coalesce(jsonb_agg(jsonb_build_object('id',s.id,'public_name',s.public_name,'country',s.country,'city',s.city,'verification_status',s.verification_status,'created_at',s.created_at) order by s.created_at desc),'[]'::jsonb) into v_suppliers from (select * from public.marketplace_suppliers order by created_at desc limit 10) s;
  end if;
  v_data:=v_data||jsonb_build_object('suppliers',jsonb_build_object('count',v_count,'items',coalesce(v_suppliers,'[]'::jsonb)));
 end if;
 if 'products.read'=any(v_permissions) then
  select count(*) into v_count from public.marketplace_products;
  select coalesce(jsonb_agg(jsonb_build_object('id',p.id,'title',p.title,'category',p.category,'moderation_status',p.moderation_status,'created_at',p.created_at) order by p.created_at desc),'[]'::jsonb) into v_products from (select * from public.marketplace_products order by created_at desc limit 10) p;
  v_data:=v_data||jsonb_build_object('products',jsonb_build_object('count',v_count,'items',coalesce(v_products,'[]'::jsonb)));
 end if;
 if 'automation.read'=any(v_permissions) then
  select count(*) into v_count from public.automation_event_inbox where status in ('received','queued');
  select coalesce(jsonb_agg(jsonb_build_object('id',e.id,'event_type',e.event_type,'status',e.status,'created_at',e.created_at) order by e.created_at desc),'[]'::jsonb) into v_events from (select * from public.automation_event_inbox order by created_at desc limit 10) e;
  v_data:=v_data||jsonb_build_object('automation',jsonb_build_object('pending',v_count,'items',coalesce(v_events,'[]'::jsonb)));
 end if;
 return v_data;
end;$$;
revoke all on function public.team_workspace_data() from public,anon;
grant execute on function public.team_workspace_data() to authenticated;
