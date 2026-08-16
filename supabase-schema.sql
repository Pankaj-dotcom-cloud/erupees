-- Run this entire file in Supabase: SQL Editor → New query → Run.
create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  name text not null,
  email text not null,
  created_at timestamptz not null default now()
);

create table if not exists public.transactions (
  id text primary key,
  user_id uuid not null references auth.users(id) on delete cascade default auth.uid(),
  type text not null check (type in ('income', 'expense')),
  amount numeric(12,2) not null check (amount > 0),
  category text not null,
  method text not null,
  description text,
  date date not null,
  created_at timestamptz not null default now()
);
create index if not exists transactions_user_date_idx on public.transactions(user_id, date desc);

create table if not exists public.categories (
  id text primary key,
  user_id uuid not null references auth.users(id) on delete cascade default auth.uid(),
  name text not null,
  unique(user_id, name)
);

create table if not exists public.budgets (
  user_id uuid primary key references auth.users(id) on delete cascade default auth.uid(),
  amount numeric(12,2) not null check (amount > 0),
  updated_at timestamptz not null default now()
);

create table if not exists public.goals (
  id text primary key,
  user_id uuid not null references auth.users(id) on delete cascade default auth.uid(),
  name text not null,
  target numeric(12,2) not null check (target > 0),
  current numeric(12,2) not null default 0 check (current >= 0),
  emoji text not null default '✦'
);

alter table public.profiles enable row level security;
alter table public.transactions enable row level security;
alter table public.categories enable row level security;
alter table public.budgets enable row level security;
alter table public.goals enable row level security;

create policy "profiles own record" on public.profiles for all using (auth.uid() = id) with check (auth.uid() = id);
create policy "transactions own records" on public.transactions for all using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy "categories own records" on public.categories for all using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy "budget own record" on public.budgets for all using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy "goals own records" on public.goals for all using (auth.uid() = user_id) with check (auth.uid() = user_id);

grant select, insert, update, delete on public.profiles to authenticated;
grant select, insert, update, delete on public.transactions to authenticated;
grant select, insert, update, delete on public.categories to authenticated;
grant select, insert, update, delete on public.budgets to authenticated;
grant select, insert, update, delete on public.goals to authenticated;
