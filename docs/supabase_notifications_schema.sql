-- Adsscope Step 28: Push Notifications, In-App Notifications, Device Tokens & Preferences
-- Execute manually in Supabase Dashboard -> SQL Editor for project: labhvsukmpfftnyumifg

-- 1. In-app notifications table
create table if not exists public.notifications (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.users(id) on delete cascade,
  title text not null check (char_length(trim(title)) > 0),
  message text not null check (char_length(trim(message)) > 0),
  notification_type text not null check (
    notification_type in (
      'automation_success',
      'automation_failed',
      'sms_quota_80',
      'sms_quota_100',
      'whatsapp_attention',
      'subscription_activated',
      'subscription_expiring',
      'payment_success',
      'payment_failed',
      'security_alert'
    )
  ),
  is_read boolean not null default false,
  related_record_id uuid,
  metadata jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now()
);

create index if not exists idx_notifications_user_created
  on public.notifications(user_id, created_at desc);

create index if not exists idx_notifications_user_unread
  on public.notifications(user_id, is_read, created_at desc);

alter table public.notifications enable row level security;

drop policy if exists "notifications_select_own" on public.notifications;
create policy "notifications_select_own"
  on public.notifications
  for select
  to authenticated
  using (auth.uid() = user_id);

drop policy if exists "notifications_update_own_read" on public.notifications;
create policy "notifications_update_own_read"
  on public.notifications
  for update
  to authenticated
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

drop policy if exists "notifications_delete_own" on public.notifications;
create policy "notifications_delete_own"
  on public.notifications
  for delete
  to authenticated
  using (auth.uid() = user_id);

-- Note: No INSERT policy for `authenticated` role so critical billing, usage,
-- automation, and security notifications can only be inserted by trusted
-- backend processes using the service role.

grant select, update, delete on public.notifications to authenticated;

-- 2. FCM device tokens table
create table if not exists public.device_tokens (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.users(id) on delete cascade,
  fcm_token text not null check (char_length(trim(fcm_token)) > 0),
  platform text not null default 'android' check (platform in ('android', 'ios', 'web')),
  is_active boolean not null default true,
  last_seen_at timestamptz not null default now(),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (user_id, fcm_token)
);

create index if not exists idx_device_tokens_user_active
  on public.device_tokens(user_id, is_active);

alter table public.device_tokens enable row level security;

drop policy if exists "device_tokens_select_own" on public.device_tokens;
create policy "device_tokens_select_own"
  on public.device_tokens
  for select
  to authenticated
  using (auth.uid() = user_id);

drop policy if exists "device_tokens_insert_own" on public.device_tokens;
create policy "device_tokens_insert_own"
  on public.device_tokens
  for insert
  to authenticated
  with check (auth.uid() = user_id);

drop policy if exists "device_tokens_update_own" on public.device_tokens;
create policy "device_tokens_update_own"
  on public.device_tokens
  for update
  to authenticated
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

drop policy if exists "device_tokens_delete_own" on public.device_tokens;
create policy "device_tokens_delete_own"
  on public.device_tokens
  for delete
  to authenticated
  using (auth.uid() = user_id);

grant select, insert, update, delete on public.device_tokens to authenticated;

-- 3. User notification preferences table
create table if not exists public.notification_settings (
  user_id uuid primary key references public.users(id) on delete cascade,
  sms_alerts boolean not null default true,
  whatsapp_alerts boolean not null default true,
  call_alerts boolean not null default true,
  failed_alerts boolean not null default true,
  usage_notifications boolean not null default true,
  low_sms_warnings boolean not null default true,
  subscription_notifications boolean not null default true,
  product_updates boolean not null default false,
  security_alerts boolean not null default true check (security_alerts = true),
  updated_at timestamptz not null default now()
);

alter table public.notification_settings enable row level security;

drop policy if exists "notification_settings_select_own" on public.notification_settings;
create policy "notification_settings_select_own"
  on public.notification_settings
  for select
  to authenticated
  using (auth.uid() = user_id);

drop policy if exists "notification_settings_upsert_own" on public.notification_settings;
create policy "notification_settings_upsert_own"
  on public.notification_settings
  for insert
  to authenticated
  with check (auth.uid() = user_id and security_alerts = true);

drop policy if exists "notification_settings_update_own" on public.notification_settings;
create policy "notification_settings_update_own"
  on public.notification_settings
  for update
  to authenticated
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id and security_alerts = true);

grant select, insert, update on public.notification_settings to authenticated;
