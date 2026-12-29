-- Adsscope Step 23: SMS Logs Table & RLS Policy Migration
-- Reuses public.automations and public.automation_rules from Step 22.
-- Run in Supabase Dashboard -> SQL Editor for project: labhvsukmpfftnyumifg

create table if not exists public.sms_logs (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.users(id) on delete cascade,
  automation_id uuid references public.automations(id) on delete set null,
  sender_number text not null,
  sender_hash text,
  message_direction text not null check (message_direction in ('inbound', 'outbound')),
  message_status text not null check (message_status in ('successful', 'pending', 'failed', 'skipped')),
  failure_reason text,
  created_at timestamptz not null default now()
);

create index if not exists idx_sms_logs_user_created
  on public.sms_logs(user_id, created_at desc);

create index if not exists idx_sms_logs_automation_id
  on public.sms_logs(automation_id);

alter table public.sms_logs enable row level security;

drop policy if exists "sms_logs_select_own" on public.sms_logs;
create policy "sms_logs_select_own" on public.sms_logs
  for select using (auth.uid() = user_id);

drop policy if exists "sms_logs_insert_own" on public.sms_logs;
create policy "sms_logs_insert_own" on public.sms_logs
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

grant select, insert on public.sms_logs to authenticated;
