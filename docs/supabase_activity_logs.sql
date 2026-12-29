-- Adsscope Step 26: Unified Activity History & Automation Logs Schema + RLS
-- Run in Supabase Dashboard -> SQL Editor for project: labhvsukmpfftnyumifg

create table if not exists public.activity_logs (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.users(id) on delete cascade,
  automation_id uuid references public.automations(id) on delete set null,
  channel text not null check (channel in ('SMS', 'WhatsApp', 'Call')),
  event_type text not null,
  event_description text not null,
  execution_status text not null
    check (execution_status in ('success', 'failed', 'pending', 'skipped')),
  external_reference_id text,
  error_code text,
  metadata jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now()
);

create index if not exists idx_activity_logs_user_id
  on public.activity_logs(user_id);

create index if not exists idx_activity_logs_channel
  on public.activity_logs(channel);

create index if not exists idx_activity_logs_status
  on public.activity_logs(execution_status);

create index if not exists idx_activity_logs_created_at
  on public.activity_logs(created_at desc);

create index if not exists idx_activity_logs_automation_id
  on public.activity_logs(automation_id);

alter table public.activity_logs enable row level security;

drop policy if exists "activity_logs_select_own" on public.activity_logs;
create policy "activity_logs_select_own" on public.activity_logs
  for select using (auth.uid() = user_id);

drop policy if exists "activity_logs_insert_own" on public.activity_logs;
create policy "activity_logs_insert_own" on public.activity_logs
  for insert with check (
    auth.uid() = user_id
    and (
      automation_id is null
      or exists (
        select 1
        from public.automations a
        where a.id = automation_id
          and a.user_id = auth.uid()
      )
    )
  );

grant select, insert on public.activity_logs to authenticated;
