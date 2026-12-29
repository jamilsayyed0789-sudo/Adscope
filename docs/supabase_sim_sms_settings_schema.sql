-- Adsscope: Free SIM-Based SMS Auto-Reply Settings & Log Extensions
-- Execute manually in Supabase Dashboard -> SQL Editor for project: labhvsukmpfftnyumifg

create table if not exists public.sms_auto_reply_settings (
  user_id uuid primary key references public.users(id) on delete cascade,
  auto_reply_enabled boolean not null default false,
  default_reply text not null default 'Thank you for contacting us. We will get back to you shortly.',
  selected_sim_subscription_id integer,
  selected_sim_label text,
  daily_limit integer not null default 100 check (daily_limit > 0 and daily_limit <= 5000),
  monthly_limit integer not null default 500 check (monthly_limit > 0 and monthly_limit <= 50000),
  working_hours jsonb not null default '{"start":"09:00","end":"21:00","active_days":[1,2,3,4,5,6,7]}'::jsonb,
  keyword_rules jsonb not null default '[]'::jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

alter table public.sms_auto_reply_settings enable row level security;

drop policy if exists "sms_auto_reply_settings_select_own" on public.sms_auto_reply_settings;
create policy "sms_auto_reply_settings_select_own"
  on public.sms_auto_reply_settings
  for select
  to authenticated
  using (auth.uid() = user_id);

drop policy if exists "sms_auto_reply_settings_insert_own" on public.sms_auto_reply_settings;
create policy "sms_auto_reply_settings_insert_own"
  on public.sms_auto_reply_settings
  for insert
  to authenticated
  with check (auth.uid() = user_id);

drop policy if exists "sms_auto_reply_settings_update_own" on public.sms_auto_reply_settings;
create policy "sms_auto_reply_settings_update_own"
  on public.sms_auto_reply_settings
  for update
  to authenticated
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

grant select, insert, update on public.sms_auto_reply_settings to authenticated;

-- Non-destructive creation/extension of sms_logs for SIM tracking
create table if not exists public.sms_logs (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.users(id) on delete cascade,
  automation_id uuid,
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
  for insert with check (auth.uid() = user_id);

grant select, insert on public.sms_logs to authenticated;

alter table public.sms_logs
  add column if not exists selected_sim_label text,
  add column if not exists subscription_id integer;
