-- iProud Trading initial schema proposal for Supabase/PostgreSQL.
-- Apply only after creating a Supabase project and reviewing this migration.
create extension if not exists pgcrypto;

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  display_name text,
  timezone text not null default 'America/Jamaica',
  membership_tier text not null default 'free' check (membership_tier in ('free','premium')),
  created_at timestamptz not null default now()
);

create table if not exists public.trade_plans (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  symbol text not null,
  direction text not null check (direction in ('buy','sell','watch')),
  timeframe text,
  entry_idea text,
  stop_idea text,
  target_idea text,
  risk_percent numeric(7,3) check (risk_percent >= 0 and risk_percent <= 100),
  thesis text,
  status text not null default 'planned' check (status in ('planned','invalidated','completed','cancelled')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.journal_entries (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  symbol text not null,
  direction text,
  result text not null check (result in ('win','loss','breakeven','open')),
  pnl numeric(18,6) not null default 0,
  r_multiple numeric(12,4),
  notes text,
  traded_at timestamptz not null default now(),
  created_at timestamptz not null default now()
);

create table if not exists public.watchlists (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  name text not null,
  symbols text[] not null default '{}',
  created_at timestamptz not null default now()
);

create table if not exists public.alert_rules (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  name text not null,
  symbol text not null,
  timeframe text not null,
  rule_config jsonb not null,
  enabled boolean not null default true,
  created_at timestamptz not null default now()
);

create table if not exists public.alerts (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  rule_id uuid references public.alert_rules(id) on delete set null,
  symbol text not null,
  message text not null,
  source text,
  source_timestamp timestamptz,
  created_at timestamptz not null default now(),
  acknowledged_at timestamptz
);

alter table public.profiles enable row level security;
alter table public.trade_plans enable row level security;
alter table public.journal_entries enable row level security;
alter table public.watchlists enable row level security;
alter table public.alert_rules enable row level security;
alter table public.alerts enable row level security;

create policy "profile owner can read" on public.profiles for select using (auth.uid() = id);
create policy "profile owner can insert" on public.profiles for insert with check (auth.uid() = id);
create policy "profile owner can update" on public.profiles for update using (auth.uid() = id) with check (auth.uid() = id);

create policy "plans owner access" on public.trade_plans for all using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy "journal owner access" on public.journal_entries for all using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy "watchlists owner access" on public.watchlists for all using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy "alert rules owner access" on public.alert_rules for all using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy "alerts owner access" on public.alerts for all using (auth.uid() = user_id) with check (auth.uid() = user_id);

-- Important: create a trigger to provision profiles from auth.users in a later reviewed migration.
-- Do not put the Supabase service-role key in client-side code.
