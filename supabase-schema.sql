-- SALARY: schema database + keamanan per pengguna
create extension if not exists pgcrypto;

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  display_name text not null default 'Pengguna',
  email text,
  note text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.categories (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  name text not null,
  created_at timestamptz not null default now(),
  unique (user_id, name)
);

create table if not exists public.transactions (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  transaction_date date not null,
  mode text not null check (mode in ('Planning','Actual')),
  type text not null check (type in ('income','expense')),
  category text not null,
  description text not null,
  amount numeric(18,2) not null check (amount > 0),
  note text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.savings_goals (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  name text not null,
  target numeric(18,2) not null check (target > 0),
  saved numeric(18,2) not null default 0 check (saved >= 0),
  target_date date,
  note text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists transactions_user_date_idx on public.transactions(user_id, transaction_date);
create index if not exists goals_user_idx on public.savings_goals(user_id);
create index if not exists categories_user_idx on public.categories(user_id);

alter table public.profiles enable row level security;
alter table public.categories enable row level security;
alter table public.transactions enable row level security;
alter table public.savings_goals enable row level security;

drop policy if exists "profile owner access" on public.profiles;
create policy "profile owner access" on public.profiles
for all to authenticated using (id = (select auth.uid())) with check (id = (select auth.uid()));

drop policy if exists "category owner access" on public.categories;
create policy "category owner access" on public.categories
for all to authenticated using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));

drop policy if exists "transaction owner access" on public.transactions;
create policy "transaction owner access" on public.transactions
for all to authenticated using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));

drop policy if exists "goal owner access" on public.savings_goals;
create policy "goal owner access" on public.savings_goals
for all to authenticated using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));

grant usage on schema public to authenticated;
grant select, insert, update, delete on public.profiles, public.categories, public.transactions, public.savings_goals to authenticated;
