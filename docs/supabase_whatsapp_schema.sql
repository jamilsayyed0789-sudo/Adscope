-- Adsscope Step 24: Official Meta WhatsApp Business Platform Schema + RLS
-- Reuses public.automations and public.automation_rules from Step 22.
-- Run in Supabase Dashboard -> SQL Editor for project: labhvsukmpfftnyumifg

-- 1. Connected WhatsApp Business Accounts (public metadata only; NO tokens)
create table if not exists public.whatsapp_accounts (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.users(id) on delete cascade,
  business_id uuid not null references public.businesses(id) on delete cascade,
  meta_business_portfolio_id text,
  waba_id text not null,
  phone_number_id text unique not null,
  display_phone_number text not null,
  connection_status text not null default 'not_connected'
    check (connection_status in ('not_connected', 'pending', 'connected', 'expired', 'error')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- 2. Backend-Only Encrypted Credentials Table (NO client RLS policies)
create table if not exists public.whatsapp_credentials (
  id uuid primary key default gen_random_uuid(),
  whatsapp_account_id uuid unique not null references public.whatsapp_accounts(id) on delete cascade,
  encrypted_access_token text not null,
  token_expires_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- 3. WhatsApp Message Logs (with unique meta_message_id for webhook idempotency)
create table if not exists public.whatsapp_logs (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.users(id) on delete cascade,
  whatsapp_account_id uuid references public.whatsapp_accounts(id) on delete set null,
  automation_id uuid references public.automations(id) on delete set null,
  message_direction text not null check (message_direction in ('inbound', 'outbound')),
  meta_message_id text unique,
  customer_phone_masked text not null,
  message_type text not null default 'service_reply'
    check (message_type in ('service_reply', 'template')),
  template_name text,
  template_category text,
  message_status text not null check (message_status in ('sent', 'delivered', 'read', 'failed')),
  error_code text,
  error_message text,
  created_at timestamptz not null default now()
);

-- 4. Indexes
create index if not exists idx_whatsapp_accounts_user_id
  on public.whatsapp_accounts(user_id);

create index if not exists idx_whatsapp_logs_user_created
  on public.whatsapp_logs(user_id, created_at desc);

create index if not exists idx_whatsapp_logs_meta_id
  on public.whatsapp_logs(meta_message_id);

-- 5. Enable Row Level Security
alter table public.whatsapp_accounts enable row level security;
alter table public.whatsapp_credentials enable row level security;
alter table public.whatsapp_logs enable row level security;

-- 6. RLS Policies
drop policy if exists "wa_accounts_select_own" on public.whatsapp_accounts;
create policy "wa_accounts_select_own" on public.whatsapp_accounts
  for select using (auth.uid() = user_id);

drop policy if exists "wa_accounts_delete_own" on public.whatsapp_accounts;
create policy "wa_accounts_delete_own" on public.whatsapp_accounts
  for delete using (auth.uid() = user_id);

drop policy if exists "wa_logs_select_own" on public.whatsapp_logs;
create policy "wa_logs_select_own" on public.whatsapp_logs
  for select using (auth.uid() = user_id);

-- Note: public.whatsapp_credentials intentionally has ZERO policies for
-- authenticated/anon roles; only backend service_role can read/write tokens.

grant select, delete on public.whatsapp_accounts to authenticated;
grant select on public.whatsapp_logs to authenticated;
