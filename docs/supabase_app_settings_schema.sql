-- Adsscope Step 29: App Preferences & Account Deletion Requests
-- Execute manually in Supabase Dashboard -> SQL Editor for project: labhvsukmpfftnyumifg

-- 1. User app preferences (language & theme metadata)
create table if not exists public.app_preferences (
  user_id uuid primary key references public.users(id) on delete cascade,
  language_code text not null default 'en' check (language_code in ('en', 'hi')),
  theme_mode text not null default 'dark' check (theme_mode in ('dark')),
  updated_at timestamptz not null default now()
);

alter table public.app_preferences enable row level security;

drop policy if exists "app_preferences_select_own" on public.app_preferences;
create policy "app_preferences_select_own"
  on public.app_preferences
  for select
  to authenticated
  using (auth.uid() = user_id);

drop policy if exists "app_preferences_insert_own" on public.app_preferences;
create policy "app_preferences_insert_own"
  on public.app_preferences
  for insert
  to authenticated
  with check (auth.uid() = user_id);

drop policy if exists "app_preferences_update_own" on public.app_preferences;
create policy "app_preferences_update_own"
  on public.app_preferences
  for update
  to authenticated
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

grant select, insert, update on public.app_preferences to authenticated;

-- 2. Account deletion requests (processed by trusted backend service role)
create table if not exists public.account_deletion_requests (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.users(id) on delete cascade,
  reason text,
  status text not null default 'pending' check (status in ('pending', 'processing', 'completed', 'cancelled')),
  requested_at timestamptz not null default now(),
  processed_at timestamptz
);

create index if not exists idx_account_deletion_requests_user
  on public.account_deletion_requests(user_id, requested_at desc);

alter table public.account_deletion_requests enable row level security;

drop policy if exists "account_deletion_select_own" on public.account_deletion_requests;
create policy "account_deletion_select_own"
  on public.account_deletion_requests
  for select
  to authenticated
  using (auth.uid() = user_id);

drop policy if exists "account_deletion_insert_own" on public.account_deletion_requests;
create policy "account_deletion_insert_own"
  on public.account_deletion_requests
  for insert
  to authenticated
  with check (auth.uid() = user_id and status = 'pending');

grant select, insert on public.account_deletion_requests to authenticated;
