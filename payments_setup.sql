-- Raghavendra Printers admin: Dues (old bills) and amounts on orders.
-- Run in Supabase > SQL Editor > New query > Run. Safe to run more than once.

-- Old bills
create table if not exists public.payments (
  id uuid primary key default gen_random_uuid(),
  customer text,
  phone text,
  work text,
  work_date date,
  total numeric not null default 0,
  paid numeric not null default 0,
  history jsonb not null default '[]'::jsonb,
  notes text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
alter table public.payments alter column customer drop not null;

-- Only a logged-in admin can see or change old bills
alter table public.payments enable row level security;
drop policy if exists "Admins manage payments" on public.payments;
create policy "Admins manage payments" on public.payments
  for all to authenticated using (true) with check (true);
revoke all on public.payments from anon;
grant select, insert, update, delete on public.payments to authenticated;

-- Phone number, total amount and amount received on orders
alter table public.orders add column if not exists phone text;
alter table public.orders add column if not exists total numeric;
alter table public.orders add column if not exists paid numeric;

-- Make the changes usable straight away
notify pgrst, 'reload schema';
