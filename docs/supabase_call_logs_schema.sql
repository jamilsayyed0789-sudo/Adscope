-- Adsscope Step 25: Call Logs Table & RLS Policy Migration
-- Reuses public.automations and public.automation_rules from Step 22.
-- Run in Supabase Dashboard -> SQL Editor for project: labhvsukmpfftnyumifg

create table if not exists public.call_logs (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.users(id) on delete cascade,
  automation_id uuid references public.automations(id) on delete set null,
  phone_number text not null,
  call_event_type text not null
    check (call_event_type in ('incoming', 'missed', 'rejected', 'outgoing', 'unanswered')),
  event_timestamp timestamptz not null,
  action_status text not null
    check (action_status in ('successful', 'failed', 'skipped')),
  response_action text not null default 'none',
  failure_reason text,
  created_at timestamptz not null default now()
);

create index if not exists idx_call_logs_user_event_time
  on public.call_logs(user_id, event_timestamp desc);

create index if not exists idx_call_logs_automation_id
  on public.call_logs(automation_id);

alter table public.call_logs enable row level security;

drop policy if exists "call_logs_select_own" on public.call_logs;
create policy "call_logs_select_own" on public.call_logs
  for select using (auth.uid() = user_id);

drop policy if exists "call_logs_insert_own" on public.call_logs;
create policy "call_logs_insert_own" on public.call_logs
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

grant select, insert on public.call_logs to authenticated;
