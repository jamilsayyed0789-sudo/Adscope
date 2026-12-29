-- Adsscope Step 19: Supabase Auth, User Profiles, Businesses & RLS Setup
-- Run this script in the Supabase SQL Editor for project: labhvsukmpfftnyumifg

-- 1. Tables
create table if not exists public.users (
  id uuid primary key references auth.users(id) on delete cascade,
  email text unique not null,
  mobile_number text,
  role text not null default 'customer' check (role in ('customer', 'admin')),
  account_status text not null default 'pending_verification'
    check (account_status in ('pending_verification', 'active', 'suspended', 'deleted')),
  email_verified boolean not null default false,
  onboarding_completed boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.user_profiles (
  id uuid primary key default gen_random_uuid(),
  user_id uuid unique not null references public.users(id) on delete cascade,
  full_name text not null,
  avatar_url text,
  preferred_language text not null default 'en-IN',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.businesses (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.users(id) on delete cascade,
  business_name text not null,
  category text,
  contact_email text,
  contact_phone text,
  address text,
  logo_url text,
  working_hours text not null default '10:00 AM - 8:30 PM',
  timezone text not null default 'Asia/Kolkata',
  default_signature text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- 2. Enable Row Level Security
alter table public.users enable row level security;
alter table public.user_profiles enable row level security;
alter table public.businesses enable row level security;

-- 3. RLS Policies (Users can only read/update their own records; never self-assign admin)
drop policy if exists "users_select_own" on public.users;
create policy "users_select_own" on public.users
  for select using (auth.uid() = id);

drop policy if exists "users_update_own_safe" on public.users;
create policy "users_update_own_safe" on public.users
  for update using (auth.uid() = id)
  with check (
    auth.uid() = id
    and role = 'customer'
  );

drop policy if exists "profiles_select_own" on public.user_profiles;
create policy "profiles_select_own" on public.user_profiles
  for select using (auth.uid() = user_id);

drop policy if exists "profiles_update_own" on public.user_profiles;
create policy "profiles_update_own" on public.user_profiles
  for update using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

drop policy if exists "businesses_select_own" on public.businesses;
create policy "businesses_select_own" on public.businesses
  for select using (auth.uid() = user_id);

drop policy if exists "businesses_insert_own" on public.businesses;
create policy "businesses_insert_own" on public.businesses
  for insert with check (auth.uid() = user_id);

drop policy if exists "businesses_update_own" on public.businesses;
create policy "businesses_update_own" on public.businesses
  for update using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

-- 4. Automatic Profile & Business Creation Trigger on Signup
-- Hardcodes role = 'customer' regardless of any client metadata.
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  v_full_name text;
  v_business_name text;
  v_mobile text;
  v_verified boolean;
begin
  v_full_name := coalesce(nullif(trim(new.raw_user_meta_data ->> 'full_name'), ''), 'Adsscope User');
  v_business_name := coalesce(nullif(trim(new.raw_user_meta_data ->> 'business_name'), ''), 'My Business');
  v_mobile := nullif(trim(new.raw_user_meta_data ->> 'mobile_number'), '');
  v_verified := new.email_confirmed_at is not null;

  insert into public.users (id, email, mobile_number, role, account_status, email_verified)
  values (
    new.id,
    new.email,
    v_mobile,
    'customer',
    case when v_verified then 'active' else 'pending_verification' end,
    v_verified
  )
  on conflict (id) do nothing;

  insert into public.user_profiles (user_id, full_name)
  values (new.id, v_full_name)
  on conflict (user_id) do nothing;

  insert into public.businesses (user_id, business_name, contact_email, contact_phone)
  values (new.id, v_business_name, new.email, v_mobile)
  on conflict do nothing;

  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute procedure public.handle_new_user();

-- 5. Sync email verification status when user confirms email
create or replace function public.handle_user_email_verified()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  if new.email_confirmed_at is not null and old.email_confirmed_at is null then
    update public.users
    set email_verified = true,
        account_status = 'active',
        updated_at = now()
    where id = new.id;
  end if;
  return new;
end;
$$;

drop trigger if exists on_auth_user_verified on auth.users;
create trigger on_auth_user_verified
  after update of email_confirmed_at on auth.users
  for each row execute procedure public.handle_user_email_verified();
