-- DEV ONLY: Marketplace + Central de Automação
-- Project ref: stdlhlgdmoxzrzliownz
-- This migration is idempotent for table/index/trigger creation. Do not run against production.
create extension if not exists pgcrypto with schema extensions;

create table if not exists public.marketplace_suppliers (
 id uuid primary key default gen_random_uuid(),
 owner_user_id uuid not null unique references auth.users(id) on delete cascade,
 public_name text not null check(length(trim(public_name)) between 2 and 120),
 legal_name text, business_type text, country text not null default 'China', city text,
 contact_name text, contact_email text, contact_phone text, description text,
 verification_status text not null default 'pending' check(verification_status in('pending','approved','rejected','suspended')),
 verification_notes text, verified_at timestamptz, verified_by uuid references auth.users(id),
 created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);
create table if not exists public.marketplace_products (
 id uuid primary key default gen_random_uuid(),
 supplier_id uuid not null references public.marketplace_suppliers(id) on delete restrict,
 title text not null check(length(trim(title)) between 3 and 180), description text, category text not null,
 origin_country text not null default 'China', indicative_price numeric(14,2),
 price_currency text not null default 'USD', minimum_quantity integer not null default 1 check(minimum_quantity>0),
 options jsonb not null default '{}'::jsonb check(jsonb_typeof(options)='object'),
 image_urls text[] not null default '{}',
 availability text not null default 'on_request' check(availability in('in_stock','on_request','out_of_stock')),
 moderation_status text not null default 'pending' check(moderation_status in('draft','pending','approved','rejected','paused')),
 moderation_notes text, reviewed_by uuid references auth.users(id), reviewed_at timestamptz,
 created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);
create table if not exists public.marketplace_import_requests (
 id uuid primary key default gen_random_uuid(), request_code text not null unique,
 buyer_user_id uuid not null references auth.users(id) on delete restrict,
 product_id uuid not null references public.marketplace_products(id) on delete restrict,
 selected_options jsonb not null default '{}'::jsonb check(jsonb_typeof(selected_options)='object'),
 quantity integer not null check(quantity>0), destination_province text not null, destination_city text,
 buyer_phone text not null, buyer_notes text,
 status text not null default 'received' check(status in('received','under_review','quoted','awaiting_payment','confirmed','purchasing','in_transit','customs','ready_for_delivery','completed','cancelled')),
 quoted_total numeric(14,2), quoted_currency text not null default 'USD', service_fee numeric(14,2),
 commission_type text check(commission_type in('fixed','percentage')), commission_value numeric(14,2), commission_amount numeric(14,2),
 internal_notes text, assigned_to uuid references auth.users(id),
 created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);
create table if not exists public.marketplace_request_events (
 id uuid primary key default gen_random_uuid(), request_id uuid not null references public.marketplace_import_requests(id) on delete cascade,
 actor_user_id uuid references auth.users(id), previous_status text, new_status text not null,
 note text, visible_to_buyer boolean not null default true, created_at timestamptz not null default now()
);
create index if not exists marketplace_products_public_idx on public.marketplace_products(moderation_status,category,created_at desc);
create index if not exists marketplace_products_supplier_idx on public.marketplace_products(supplier_id,created_at desc);
create index if not exists marketplace_requests_buyer_idx on public.marketplace_import_requests(buyer_user_id,created_at desc);
create index if not exists marketplace_requests_status_idx on public.marketplace_import_requests(status,created_at desc);
create index if not exists marketplace_events_request_idx on public.marketplace_request_events(request_id,created_at desc);

alter table public.marketplace_suppliers enable row level security;
alter table public.marketplace_products enable row level security;
alter table public.marketplace_import_requests enable row level security;
alter table public.marketplace_request_events enable row level security;

drop policy if exists marketplace_suppliers_admin_all on public.marketplace_suppliers;
create policy marketplace_suppliers_admin_all on public.marketplace_suppliers for all to authenticated
 using((auth.jwt()->'app_metadata'->>'role')='admin') with check((auth.jwt()->'app_metadata'->>'role')='admin');
drop policy if exists marketplace_suppliers_owner_select on public.marketplace_suppliers;
create policy marketplace_suppliers_owner_select on public.marketplace_suppliers for select to authenticated using(owner_user_id=auth.uid());
drop policy if exists marketplace_suppliers_owner_insert on public.marketplace_suppliers;
create policy marketplace_suppliers_owner_insert on public.marketplace_suppliers for insert to authenticated with check(owner_user_id=auth.uid());
drop policy if exists marketplace_suppliers_owner_update on public.marketplace_suppliers;
create policy marketplace_suppliers_owner_update on public.marketplace_suppliers for update to authenticated using(owner_user_id=auth.uid()) with check(owner_user_id=auth.uid());

drop policy if exists marketplace_products_public_read on public.marketplace_products;
create policy marketplace_products_public_read on public.marketplace_products for select to anon,authenticated using(moderation_status='approved');
drop policy if exists marketplace_products_owner_read on public.marketplace_products;
create policy marketplace_products_owner_read on public.marketplace_products for select to authenticated using(exists(select 1 from public.marketplace_suppliers s where s.id=supplier_id and s.owner_user_id=auth.uid()));
drop policy if exists marketplace_products_owner_insert on public.marketplace_products;
create policy marketplace_products_owner_insert on public.marketplace_products for insert to authenticated with check(moderation_status in('draft','pending') and exists(select 1 from public.marketplace_suppliers s where s.id=supplier_id and s.owner_user_id=auth.uid() and s.verification_status='approved'));
drop policy if exists marketplace_products_owner_update on public.marketplace_products;
create policy marketplace_products_owner_update on public.marketplace_products for update to authenticated using(exists(select 1 from public.marketplace_suppliers s where s.id=supplier_id and s.owner_user_id=auth.uid())) with check(exists(select 1 from public.marketplace_suppliers s where s.id=supplier_id and s.owner_user_id=auth.uid()));
drop policy if exists marketplace_products_admin_all on public.marketplace_products;
create policy marketplace_products_admin_all on public.marketplace_products for all to authenticated using((auth.jwt()->'app_metadata'->>'role')='admin') with check((auth.jwt()->'app_metadata'->>'role')='admin');

drop policy if exists marketplace_requests_buyer_insert on public.marketplace_import_requests;
create policy marketplace_requests_buyer_insert on public.marketplace_import_requests for insert to authenticated with check(buyer_user_id=auth.uid() and status='received' and exists(select 1 from public.marketplace_products p where p.id=product_id and p.moderation_status='approved'));
drop policy if exists marketplace_requests_buyer_read on public.marketplace_import_requests;
create policy marketplace_requests_buyer_read on public.marketplace_import_requests for select to authenticated using(buyer_user_id=auth.uid());
drop policy if exists marketplace_requests_admin_all on public.marketplace_import_requests;
create policy marketplace_requests_admin_all on public.marketplace_import_requests for all to authenticated using((auth.jwt()->'app_metadata'->>'role')='admin') with check((auth.jwt()->'app_metadata'->>'role')='admin');
drop policy if exists marketplace_events_buyer_read on public.marketplace_request_events;
create policy marketplace_events_buyer_read on public.marketplace_request_events for select to authenticated using(visible_to_buyer and exists(select 1 from public.marketplace_import_requests r where r.id=request_id and r.buyer_user_id=auth.uid()));
drop policy if exists marketplace_events_admin_all on public.marketplace_request_events;
create policy marketplace_events_admin_all on public.marketplace_request_events for all to authenticated using((auth.jwt()->'app_metadata'->>'role')='admin') with check((auth.jwt()->'app_metadata'->>'role')='admin');

create or replace function public.marketplace_guard_moderation_fields()
returns trigger language plpgsql security definer set search_path=public,auth as $$
begin
 if coalesce(auth.jwt()->'app_metadata'->>'role','')<>'admin' then
  if tg_op='INSERT' then
   if tg_table_name='marketplace_suppliers' then
    new.verification_status:='pending'; new.verification_notes:=null; new.verified_at:=null; new.verified_by:=null;
   elsif tg_table_name='marketplace_products' then
    if new.moderation_status not in('draft','pending') then new.moderation_status:='pending'; end if;
    new.moderation_notes:=null; new.reviewed_by:=null; new.reviewed_at:=null;
   end if;
  else
   if tg_table_name='marketplace_suppliers' and new.verification_status is distinct from old.verification_status then raise exception 'A verificação só pode ser alterada pela administração'; end if;
   if tg_table_name='marketplace_products' and (new.moderation_status is distinct from old.moderation_status or new.moderation_notes is distinct from old.moderation_notes or new.reviewed_by is distinct from old.reviewed_by or new.reviewed_at is distinct from old.reviewed_at) then raise exception 'A moderação só pode ser alterada pela administração'; end if;
  end if;
 end if;
 if tg_op='UPDATE' then new.updated_at:=now(); end if;
 return new;
end $$;
drop trigger if exists marketplace_suppliers_guard on public.marketplace_suppliers;
create trigger marketplace_suppliers_guard before insert or update on public.marketplace_suppliers for each row execute function public.marketplace_guard_moderation_fields();
drop trigger if exists marketplace_products_guard on public.marketplace_products;
create trigger marketplace_products_guard before insert or update on public.marketplace_products for each row execute function public.marketplace_guard_moderation_fields();

create or replace function public.marketplace_enqueue_automation()
returns trigger language plpgsql security definer set search_path=public,auth as $$
declare v_event_id uuid; v_task_id uuid; v_workflow_id uuid; v_type text; v_case text; v_title text; v_summary text; v_payload jsonb;
begin
 if tg_table_name='marketplace_suppliers' then
  v_type:='marketplace.supplier.submitted';v_case:='supplier_review';v_title:='Novo fornecedor para verificação';v_summary:='Foi submetido um novo perfil de fornecedor.';
  v_payload:=jsonb_build_object('supplier_id',new.id,'owner_user_id',new.owner_user_id,'public_name',new.public_name);
 elsif tg_table_name='marketplace_products' then
  v_type:='marketplace.product.submitted';v_case:='product_review';v_title:='Novo produto para moderação';v_summary:='Um fornecedor submeteu um produto para análise.';
  v_payload:=jsonb_build_object('product_id',new.id,'supplier_id',new.supplier_id,'title',new.title);
 else
  v_type:='marketplace.import_request.created';v_case:='import_request_review';v_title:='Novo pedido de importação';v_summary:='Um cliente solicitou uma cotação de importação.';
  v_payload:=jsonb_build_object('request_id',new.id,'request_code',new.request_code,'product_id',new.product_id,'buyer_user_id',new.buyer_user_id,'quantity',new.quantity);
 end if;
 insert into public.automation_event_inbox(source,event_type,idempotency_key,payload,status)
 values('marketplace',v_type,'marketplace:'||tg_table_name||':'||new.id::text,v_payload,'received')
 on conflict(idempotency_key) do nothing returning id into v_event_id;
 if v_event_id is null then return new; end if;
 select id into v_workflow_id from public.automation_workflows where workflow_key=case when v_case='supplier_review' then 'business.supplier_review' when v_case='product_review' then 'business.product_review' else 'business.import_request_review' end limit 1;
 insert into public.automation_tasks(workflow_id,task_key,payload,status) values(v_workflow_id,v_type||':'||new.id::text,jsonb_build_object('event_id',v_event_id,'case_type',v_case,'entity_payload',v_payload),'pending') returning id into v_task_id;
 update public.automation_event_inbox set status='queued',task_id=v_task_id where id=v_event_id;
 insert into public.automation_cases(event_id,case_type,priority,status,title,summary,metadata)
 values(v_event_id,v_case,case when v_case='import_request_review' then 'high' else 'normal' end,'pending_review',v_title,v_summary,v_payload);
 return new;
end $$;
alter table public.automation_cases drop constraint if exists automation_cases_case_type_check;
alter table public.automation_cases add constraint automation_cases_case_type_check check(case_type in('supplier_review','product_review','premium_payment_review','academy_order_review','academy_payment_review','import_request_review'));
insert into public.automation_workflows(name,description,workflow_key,category,status,configuration)
values('Revisão de pedidos de importação','Triagem e acompanhamento de pedidos recebidos no Marketplace.','business.import_request_review','marketplace','active','{"requires_human_approval":true,"notifications":"manual_until_configured"}'::jsonb)
on conflict(workflow_key) do update set status='active',updated_at=now();
drop trigger if exists marketplace_supplier_enqueue on public.marketplace_suppliers;
create trigger marketplace_supplier_enqueue after insert on public.marketplace_suppliers for each row execute function public.marketplace_enqueue_automation();
drop trigger if exists marketplace_product_enqueue on public.marketplace_products;
create trigger marketplace_product_enqueue after insert on public.marketplace_products for each row execute function public.marketplace_enqueue_automation();
drop trigger if exists marketplace_request_enqueue on public.marketplace_import_requests;
create trigger marketplace_request_enqueue after insert on public.marketplace_import_requests for each row execute function public.marketplace_enqueue_automation();

create or replace function public.marketplace_prepare_import_request()
returns trigger language plpgsql security definer set search_path=public,auth as $$
begin
 new.buyer_user_id:=auth.uid();new.status:='received';new.quoted_total:=null;new.service_fee:=null;new.commission_type:=null;new.commission_value:=null;new.commission_amount:=null;new.internal_notes:=null;new.assigned_to:=null;
 if new.request_code is null or length(trim(new.request_code))=0 then new.request_code:='IA-'||to_char(now(),'YYMMDD')||'-'||upper(substr(md5(random()::text||clock_timestamp()::text),1,8));end if;
 return new;
end $$;
drop trigger if exists marketplace_prepare_request on public.marketplace_import_requests;
create trigger marketplace_prepare_request before insert on public.marketplace_import_requests for each row execute function public.marketplace_prepare_import_request();

create or replace function public.marketplace_log_request_status()
returns trigger language plpgsql security definer set search_path=public,auth as $$
declare v_event uuid;v_workflow uuid;v_task uuid;
begin
 if new.status is distinct from old.status then
  new.updated_at:=now();
  insert into public.marketplace_request_events(request_id,actor_user_id,previous_status,new_status,note,visible_to_buyer) values(new.id,auth.uid(),old.status,new.status,null,true);
  insert into public.automation_event_inbox(source,event_type,idempotency_key,payload,status)
  values('marketplace','marketplace.import_request.status_changed','marketplace:request-status:'||new.id::text||':'||new.status,jsonb_build_object('request_id',new.id,'request_code',new.request_code,'from',old.status,'to',new.status),'received')
  on conflict(idempotency_key) do nothing returning id into v_event;
  if v_event is not null then
   select id into v_workflow from public.automation_workflows where workflow_key='business.import_request_review' limit 1;
   insert into public.automation_tasks(workflow_id,task_key,payload,status) values(v_workflow,'marketplace.import_request.status_changed:'||new.id::text||':'||new.status,jsonb_build_object('event_id',v_event,'request_id',new.id,'request_code',new.request_code,'status',new.status),'pending') returning id into v_task;
   update public.automation_event_inbox set status='queued',task_id=v_task where id=v_event;
  end if;
 end if;
 return new;
end $$;
drop trigger if exists marketplace_request_status_log on public.marketplace_import_requests;
create trigger marketplace_request_status_log before update on public.marketplace_import_requests for each row execute function public.marketplace_log_request_status();

create or replace function public.admin_access_check()
returns boolean language sql stable security invoker set search_path=public,auth as $$
 select coalesce((auth.jwt()->'app_metadata'->>'role')='admin',false);
$$;
grant execute on function public.admin_access_check() to authenticated;
grant select on public.marketplace_products to anon,authenticated;
grant select,insert,update on public.marketplace_suppliers to authenticated;
grant select,insert,update on public.marketplace_products to authenticated;
grant select,insert on public.marketplace_import_requests to authenticated;
grant select on public.marketplace_request_events to authenticated;
