-- Adsscope Step 21: Non-destructive migration for Customer Profile & Business Management
-- Run in Supabase Dashboard -> SQL Editor for project: labhvsukmpfftnyumifg

-- 1. Add missing business location & website columns safely (preserves existing rows)
alter table public.businesses
  add column if not exists city text,
  add column if not exists state text,
  add column if not exists pin_code text,
  add column if not exists country text not null default 'India',
  add column if not exists website text;

-- 2. Add PIN code format constraint (6 digits when provided) if not already present
do $$
begin
  if not exists (
    select 1
    from pg_constraint
    where conname = 'businesses_pin_code_format_chk'
  ) then
    alter table public.businesses
      add constraint businesses_pin_code_format_chk
      check (pin_code is null or pin_code = '' or pin_code ~ '^[0-9]{6}$');
  end if;
end $$;

-- 3. Ensure authenticated role has required table privileges (RLS enforces row ownership)
grant select, update on public.users to authenticated;
grant select, update on public.user_profiles to authenticated;
grant select, insert, update on public.businesses to authenticated;
