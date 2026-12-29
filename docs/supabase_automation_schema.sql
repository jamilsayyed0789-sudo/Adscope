-- Adsscope Step 22: Automation Database & Rules Engine Schema + RLS
-- Run in Supabase Dashboard -> SQL Editor for project: labhvsukmpfftnyumifg

-- 1. Automations Table
create table if not exists public.automations (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.users(id) on delete cascade,
  business_id uuid not null references public.businesses(id) on delete cascade,
  automation_name text not null check (char_length(trim(automation_name)) > 0),
  automation_type text not null check (automation_type in ('SMS', 'WhatsApp', 'Call')),
  description text,
  is_enabled boolean not null default true,
  total_executions integer not null default 0 check (total_executions >= 0),
  success_executions integer not null default 0 check (success_executions >= 0),
  failed_executions integer not null default 0 check (failed_executions >= 0),
  last_executed_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- 2. Automation Rules Table
create table if not exists public.automation_rules (
  id uuid primary key default gen_random_uuid(),
  automation_id uuid not null references public.automations(id) on delete cascade,
  trigger_type text not null check (
    trigger_type in (
      'incoming_sms',
      'incoming_whatsapp_message',
      'whatsapp_status_webhook',
      'incoming_call',
      'missed_call',
      'rejected_call',
      'outgoing_call'
    )
  ),
  conditions jsonb not null default '{}'::jsonb,
  response_type text not null default 'text_reply'
    check (response_type in ('text_reply', 'whatsapp_template', 'sms_auto_reply')),
  response_content text not null check (char_length(trim(response_content)) > 0),
  schedule_settings jsonb,
  is_enabled boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- 3. Indexes
create index if not exists idx_automations_user_id
  on public.automations(user_id);

create index if not exists idx_automations_business_id
  on public.automations(business_id);

create index if not exists idx_automations_user_type_enabled
  on public.automations(user_id, automation_type, is_enabled);

create index if not exists idx_automation_rules_automation_id
  on public.automation_rules(automation_id);

-- 4. Enable Row Level Security
alter table public.automations enable row level security;
alter table public.automation_rules enable row level security;

-- 5. RLS Policies for public.automations (verify user ownership AND business ownership)
drop policy if exists "automations_select_own" on public.automations;
create policy "automations_select_own" on public.automations
  for select using (auth.uid() = user_id);

drop policy if exists "automations_insert_own" on public.automations;
create policy "automations_insert_own" on public.automations
  for insert with check (
    auth.uid() = user_id
    and exists (
      select 1
      from public.businesses b
      where b.id = business_id
        and b.user_id = auth.uid()
    )
  );

drop policy if exists "automations_update_own" on public.automations;
create policy "automations_update_own" on public.automations
  for update using (auth.uid() = user_id)
  with check (
    auth.uid() = user_id
    and exists (
      select 1
      from public.businesses b
      where b.id = business_id
        and b.user_id = auth.uid()
    )
  );

drop policy if exists "automations_delete_own" on public.automations;
create policy "automations_delete_own" on public.automations
  for delete using (auth.uid() = user_id);

-- 6. RLS Policies for public.automation_rules (scoped via parent automation ownership)
drop policy if exists "automation_rules_select_own" on public.automation_rules;
create policy "automation_rules_select_own" on public.automation_rules
  for select using (
    exists (
      select 1
      from public.automations a
      where a.id = automation_id
        and a.user_id = auth.uid()
    )
  );

drop policy if exists "automation_rules_insert_own" on public.automation_rules;
create policy "automation_rules_insert_own" on public.automation_rules
  for insert with check (
    exists (
      select 1
      from public.automations a
      where a.id = automation_id
        and a.user_id = auth.uid()
    )
  );

drop policy if exists "automation_rules_update_own" on public.automation_rules;
create policy "automation_rules_update_own" on public.automation_rules
  for update using (
    exists (
      select 1
      from public.automations a
      where a.id = automation_id
        and a.user_id = auth.uid()
    )
  )
  with check (
    exists (
      select 1
      from public.automations a
      where a.id = automation_id
        and a.user_id = auth.uid()
    )
  );

drop policy if exists "automation_rules_delete_own" on public.automation_rules;
create policy "automation_rules_delete_own" on public.automation_rules
  for delete using (
    exists (
      select 1
      from public.automations a
      where a.id = automation_id
        and a.user_id = auth.uid()
    )
  );

-- 7. Grants for authenticated role
grant select, insert, update, delete on public.automations to authenticated;
grant select, insert, update, delete on public.automation_rules to authenticated;
