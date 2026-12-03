-- Raghavendra Printers admin: old payments / dues list.
-- Run once in Supabase > SQL Editor > New query > Run. Safe to run again.
create table if not exists public.payments (
  id uuid primary key default gen_random_uuid(),
  customer text not null,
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
alter table public.payments enable row level security;
drop policy if exists "Admins manage payments" on public.payments;
create policy "Admins manage payments" on public.payments
  for all to authenticated using (true) with check (true);
revoke all on public.payments from anon;
grant select, insert, update, delete on public.payments to authenticated;

-- Amounts on orders (total and advance), shown on the order cards.
alter table public.orders add column if not exists total numeric;
alter table public.orders add column if not exists paid numeric;

-- Make the new table and columns usable straight away.
notify pgrst, 'reload schema';

-- Phone number on orders.
alter table public.orders add column if not exists phone text;
notify pgrst, 'reload schema';
