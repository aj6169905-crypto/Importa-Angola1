-- Route every Marketplace purchase request to the Importa Angola team queue.
-- Applied only to isolated DEV project stdlhlgdmoxzrzliownz.
create or replace function public.enqueue_marketplace_import_request()
returns trigger
language plpgsql
security definer
set search_path = pg_catalog, public
as $$
declare
  v_event_id uuid;
  v_task_id uuid;
  v_workflow_id uuid;
begin
  select id into v_workflow_id
  from public.automation_workflows
  where workflow_key = 'business.import_request_review'
  limit 1;

  insert into public.automation_event_inbox
    (source, event_type, idempotency_key, payload, status)
  values
    ('importa-angola', 'marketplace.import_request_submitted',
     'marketplace.import_request:' || new.id::text,
     jsonb_build_object(
       'request_id', new.id,
       'request_code', new.request_code,
       'buyer_user_id', new.buyer_user_id,
       'product_id', new.product_id,
       'quantity', new.quantity,
       'destination_province', new.destination_province,
       'destination_city', new.destination_city
     ),
     'received')
  on conflict (idempotency_key) do update
    set idempotency_key = excluded.idempotency_key
  returning id into v_event_id;

  insert into public.automation_tasks
    (workflow_id, task_key, payload, status)
  values
    (v_workflow_id, 'marketplace.import_request_review',
     jsonb_build_object('event_id', v_event_id, 'request_id', new.id),
     'pending')
  returning id into v_task_id;

  update public.automation_event_inbox
  set task_id = v_task_id, status = 'queued'
  where id = v_event_id;

  insert into public.automation_cases
    (event_id, case_type, priority, status, title, summary, metadata)
  values
    (v_event_id, 'import_request_review', 'normal', 'pending_review',
     'Novo pedido de importação · ' || new.request_code,
     'Preparar orçamento e contactar o comprador através da equipa Importa Angola. Não encaminhar o cliente para o fornecedor.',
     jsonb_build_object(
       'request_id', new.id,
       'request_code', new.request_code,
       'buyer_user_id', new.buyer_user_id,
       'product_id', new.product_id,
       'quantity', new.quantity,
       'destination_province', new.destination_province,
       'destination_city', new.destination_city
     ))
  on conflict (event_id) do nothing;

  return new;
end;
$$;
revoke all on function public.enqueue_marketplace_import_request() from public, anon, authenticated;
drop trigger if exists trg_marketplace_import_request_queue on public.marketplace_import_requests;
create trigger trg_marketplace_import_request_queue
after insert on public.marketplace_import_requests
for each row execute function public.enqueue_marketplace_import_request();
