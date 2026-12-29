-- Adsscope Step 27: Subscription Plans, User Subscriptions, Usage Records & Payments
-- Run in Supabase Dashboard -> SQL Editor for project: labhvsukmpfftnyumifg

-- 1. Subscription Plans (configurable from backend/admin; provisional sample prices)
create table if not exists public.subscription_plans (
  id uuid primary key default gen_random_uuid(),
  plan_name text unique not null,
  monthly_price numeric(10,2) not null check (monthly_price >= 0),
  sms_limit integer not null check (sms_limit >= 0),
  feature_limits jsonb not null default '{}'::jsonb,
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- Seed provisional sample plans (idempotent)
insert into public.subscription_plans (plan_name, monthly_price, sms_limit, feature_limits, is_active)
values
  ('STARTER', 299.00, 100, '{"max_rules": 3, "usage_dashboard": false, "detailed_activity": false}'::jsonb, true),
  ('STANDARD', 499.00, 500, '{"max_rules": 15, "usage_dashboard": true, "detailed_activity": true}'::jsonb, true),
  ('BUSINESS', 799.00, 1000, '{"max_rules": -1, "usage_dashboard": true, "detailed_activity": true}'::jsonb, true)
on conflict (plan_name) do nothing;

-- 2. User Subscriptions
create table if not exists public.user_subscriptions (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.users(id) on delete cascade,
  plan_id uuid not null references public.subscription_plans(id),
  subscription_status text not null default 'pending_payment'
    check (subscription_status in ('pending_payment', 'active', 'cancelled', 'expired', 'past_due')),
  start_date timestamptz not null default now(),
  renewal_date timestamptz not null,
  end_date timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- 3. Usage Records (strictly separated by channel; idempotency_key prevents duplicates)
create table if not exists public.usage_records (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.users(id) on delete cascade,
  subscription_id uuid not null references public.user_subscriptions(id) on delete cascade,
  channel text not null check (channel in ('SMS', 'WhatsApp', 'Call')),
  usage_type text not null,
  quantity integer not null check (quantity >= 0),
  idempotency_key text unique,
  usage_date date not null default current_date,
  created_at timestamptz not null default now()
);

-- 4. Payments (INR default; updated only by verified backend webhook/checkout verifier)
create table if not exists public.payments (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.users(id) on delete cascade,
  subscription_id uuid references public.user_subscriptions(id) on delete set null,
  amount numeric(10,2) not null check (amount >= 0),
  currency text not null default 'INR',
  payment_status text not null default 'created'
    check (payment_status in ('created', 'paid', 'failed', 'refunded')),
  payment_reference text unique not null,
  created_at timestamptz not null default now()
);

-- 5. Indexes
create index if not exists idx_user_subscriptions_user_status
  on public.user_subscriptions(user_id, subscription_status);

create index if not exists idx_usage_records_user_channel_date
  on public.usage_records(user_id, channel, usage_date desc);

create index if not exists idx_usage_records_subscription
  on public.usage_records(subscription_id);

create index if not exists idx_payments_user_created
  on public.payments(user_id, created_at desc);

-- 6. Enable Row Level Security
alter table public.subscription_plans enable row level security;
alter table public.user_subscriptions enable row level security;
alter table public.usage_records enable row level security;
alter table public.payments enable row level security;

-- 7. RLS Policies
drop policy if exists "plans_select_active" on public.subscription_plans;
create policy "plans_select_active" on public.subscription_plans
  for select using (
    is_active = true
    or exists (
      select 1 from public.users u
      where u.id = auth.uid() and u.role = 'admin'
    )
  );

drop policy if exists "plans_admin_write" on public.subscription_plans;
create policy "plans_admin_write" on public.subscription_plans
  for all using (
    exists (
      select 1 from public.users u
      where u.id = auth.uid() and u.role = 'admin'
    )
  )
  with check (
    exists (
      select 1 from public.users u
      where u.id = auth.uid() and u.role = 'admin'
    )
  );

drop policy if exists "subscriptions_select_own" on public.user_subscriptions;
create policy "subscriptions_select_own" on public.user_subscriptions
  for select using (
    auth.uid() = user_id
    or exists (
      select 1 from public.users u
      where u.id = auth.uid() and u.role = 'admin'
    )
  );

drop policy if exists "usage_select_own" on public.usage_records;
create policy "usage_select_own" on public.usage_records
  for select using (
    auth.uid() = user_id
    or exists (
      select 1 from public.users u
      where u.id = auth.uid() and u.role = 'admin'
    )
  );

drop policy if exists "payments_select_own" on public.payments;
create policy "payments_select_own" on public.payments
  for select using (
    auth.uid() = user_id
    or exists (
      select 1 from public.users u
      where u.id = auth.uid() and u.role = 'admin'
    )
  );

-- Customers can read plans, their own subscriptions, usage, and payment history;
-- mutations are performed by the verified Node.js backend (service_role) or admin.
grant select on public.subscription_plans to authenticated;
grant select on public.user_subscriptions to authenticated;
grant select on public.usage_records to authenticated;
grant select on public.payments to authenticated;
