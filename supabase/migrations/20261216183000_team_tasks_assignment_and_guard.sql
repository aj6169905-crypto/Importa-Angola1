create table if not exists public.team_tasks (
 id uuid primary key default gen_random_uuid(),
 title text not null check (length(trim(title)) between 3 and 180),
 description text,
 task_type text not null default 'general' check (task_type in ('general','customer_support','logistics','supplier_review','product_review','finance','academy','content','marketing','operations')),
 priority text not null default 'normal' check (priority in ('low','normal','high','urgent')),
 status text not null default 'pending' check (status in ('pending','in_progress','blocked','completed','cancelled')),
 assigned_to uuid not null references public.team_members(user_id) on delete restrict,
 created_by uuid not null references auth.users(id),
 due_at timestamptz,
 notes text,
 created_at timestamptz not null default now(),
 updated_at timestamptz not null default now(),
 completed_at timestamptz
);
create index if not exists team_tasks_assignee_status_due_idx on public.team_tasks(assigned_to,status,due_at);
alter table public.team_tasks enable row level security;
grant select,insert,update,delete on public.team_tasks to authenticated;
drop policy if exists team_tasks_admin_all on public.team_tasks;
create policy team_tasks_admin_all on public.team_tasks for all to authenticated using ((select auth.jwt()->'app_metadata'->>'role')='admin') with check ((select auth.jwt()->'app_metadata'->>'role')='admin');
drop policy if exists team_tasks_assigned_read on public.team_tasks;
create policy team_tasks_assigned_read on public.team_tasks for select to authenticated using (assigned_to=(select auth.uid()) or created_by=(select auth.uid()));
drop policy if exists team_tasks_assigned_update on public.team_tasks;
create policy team_tasks_assigned_update on public.team_tasks for update to authenticated using (assigned_to=(select auth.uid()) and status<>'cancelled') with check (assigned_to=(select auth.uid()));
create or replace function private.guard_team_task_update()
returns trigger language plpgsql security invoker set search_path=public,auth as $$
begin
 if coalesce((select auth.jwt()->'app_metadata'->>'role')='admin',false) then return new; end if;
 if old.assigned_to is distinct from new.assigned_to or old.created_by is distinct from new.created_by or old.title is distinct from new.title or old.description is distinct from new.description or old.task_type is distinct from new.task_type or old.priority is distinct from new.priority or old.due_at is distinct from new.due_at or old.created_at is distinct from new.created_at then
  raise exception 'Colaborador só pode actualizar o estado e as notas das tarefas que lhe foram atribuídas.';
 end if;
 if new.status not in ('pending','in_progress','blocked','completed') then raise exception 'Estado de tarefa não permitido.'; end if;
 new.updated_at=now();
 if new.status='completed' then new.completed_at=coalesce(new.completed_at,now()); else new.completed_at=null; end if;
 return new;
end; $$;
drop trigger if exists team_tasks_guard_update on public.team_tasks;
create trigger team_tasks_guard_update before update on public.team_tasks for each row execute function private.guard_team_task_update();
revoke all on function private.guard_team_task_update() from public,anon,authenticated;
