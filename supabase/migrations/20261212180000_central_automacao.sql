-- IMPORTA ANGOLA — Central de Automação (fundação)
-- Executar uma única vez no SQL Editor do projecto cebzzqdhwhftoremfyys.
-- Esta migração cria apenas tabelas e uma função estreita para o agendador.
-- Não activa tarefas nem altera dados existentes.

create table if not exists public.automation_jobs (
  id uuid primary key default gen_random_uuid(),
  name text not null check (char_length(trim(name)) between 2 and 120),
  description text,
  task_type text not null default 'health_check' check (task_type in ('health_check')),
  interval_minutes integer not null default 60 check (interval_minutes between 15 and 10080),
  is_enabled boolean not null default false,
  next_run_at timestamptz,
  last_run_at timestamptz,
  created_by uuid references auth.users(id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.automation_runs (
  id uuid primary key default gen_random_uuid(),
  job_id uuid references public.automation_jobs(id) on delete set null,
  job_name_snapshot text not null,
  task_type text not null,
  status text not null check (status in ('running','succeeded','failed','failed_to_log','skipped')),
  trigger_source text not null check (trigger_source in ('manual','cron','system')),
  started_at timestamptz not null default now(),
  completed_at timestamptz,
  duration_ms integer check (duration_ms is null or duration_ms >= 0),
  result jsonb not null default '{}'::jsonb,
  error_message text,
  created_by uuid references auth.users(id) on delete set null,
  created_at timestamptz not null default now()
);

create index if not exists automation_jobs_due_idx
  on public.automation_jobs (next_run_at)
  where is_enabled = true;

create index if not exists automation_runs_started_idx
  on public.automation_runs (started_at desc);

create index if not exists automation_runs_job_idx
  on public.automation_runs (job_id, started_at desc);

alter table public.automation_jobs enable row level security;
alter table public.automation_runs enable row level security;

drop policy if exists automation_jobs_admin_select on public.automation_jobs;
create policy automation_jobs_admin_select on public.automation_jobs
  for select to authenticated using (public.admin_access_check());

drop policy if exists automation_jobs_admin_insert on public.automation_jobs;
create policy automation_jobs_admin_insert on public.automation_jobs
  for insert to authenticated with check (public.admin_access_check());

drop policy if exists automation_jobs_admin_update on public.automation_jobs;
create policy automation_jobs_admin_update on public.automation_jobs
  for update to authenticated using (public.admin_access_check()) with check (public.admin_access_check());

drop policy if exists automation_jobs_admin_delete on public.automation_jobs;
create policy automation_jobs_admin_delete on public.automation_jobs
  for delete to authenticated using (public.admin_access_check());

drop policy if exists automation_runs_admin_select on public.automation_runs;
create policy automation_runs_admin_select on public.automation_runs
  for select to authenticated using (public.admin_access_check());

drop policy if exists automation_runs_admin_insert on public.automation_runs;
create policy automation_runs_admin_insert on public.automation_runs
  for insert to authenticated with check (public.admin_access_check());

drop policy if exists automation_runs_admin_update on public.automation_runs;
create policy automation_runs_admin_update on public.automation_runs
  for update to authenticated using (public.admin_access_check()) with check (public.admin_access_check());

grant select, insert, update, delete on public.automation_jobs to authenticated;
grant select, insert, update on public.automation_runs to authenticated;
grant all on public.automation_jobs, public.automation_runs to service_role;

create or replace function public.claim_due_automation_jobs(p_limit integer default 20)
returns table (id uuid, name text, task_type text, interval_minutes integer)
language plpgsql
security definer
set search_path = ''
as $$
begin
  if coalesce(auth.role(), '') <> 'service_role' then
    raise exception 'service_role required';
  end if;

  return query
  update public.automation_jobs j
     set next_run_at = now() + make_interval(mins => j.interval_minutes),
         updated_at = now()
   where j.id in (
     select candidate.id
       from public.automation_jobs candidate
      where candidate.is_enabled = true
        and candidate.next_run_at is not null
        and candidate.next_run_at <= now()
      order by candidate.next_run_at
      for update skip locked
      limit greatest(1, least(coalesce(p_limit, 20), 100))
   )
  returning j.id, j.name, j.task_type, j.interval_minutes;
end;
$$;

revoke all on function public.claim_due_automation_jobs(integer) from public, anon, authenticated;
grant execute on function public.claim_due_automation_jobs(integer) to service_role;

comment on table public.automation_jobs is 'Tarefas registadas na Central de Automação do Importa Angola.';
comment on table public.automation_runs is 'Histórico auditável de execuções da Central de Automação.';
