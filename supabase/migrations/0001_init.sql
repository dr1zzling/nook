-- Nook MVP schema
-- Jalankan di Supabase SQL editor atau lewat CLI: supabase db push

create extension if not exists "pgcrypto";

-- ---------------------------------------------------------------- profiles
create table if not exists public.profiles (
  id uuid primary key references auth.users (id) on delete cascade,
  username text not null default 'Pelajar',
  avatar_url text,
  created_at timestamptz not null default now()
);

alter table public.profiles enable row level security;

create policy "profiles: baca sendiri"
  on public.profiles for select
  using (auth.uid() = id);

create policy "profiles: ubah sendiri"
  on public.profiles for insert
  with check (auth.uid() = id);

create policy "profiles: update sendiri"
  on public.profiles for update
  using (auth.uid() = id)
  with check (auth.uid() = id);

-- ----------------------------------------------------------- focus_sessions
create table if not exists public.focus_sessions (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users (id) on delete cascade,
  method text not null,
  focus_duration int not null default 0,   -- menit
  break_duration int not null default 0,   -- menit
  total_sessions int not null default 1,
  completed_sessions int not null default 0,
  status text not null default 'completed',
  started_at timestamptz not null,
  ended_at timestamptz not null,
  created_at timestamptz not null default now()
);

create index if not exists focus_sessions_user_ended_idx
  on public.focus_sessions (user_id, ended_at desc);

alter table public.focus_sessions enable row level security;

create policy "sessions: baca sendiri"
  on public.focus_sessions for select
  using (auth.uid() = user_id);

create policy "sessions: tulis sendiri"
  on public.focus_sessions for insert
  with check (auth.uid() = user_id);

create policy "sessions: update sendiri"
  on public.focus_sessions for update
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

create policy "sessions: hapus sendiri"
  on public.focus_sessions for delete
  using (auth.uid() = user_id);

-- -------------------------------------------------------------- study_tasks
create table if not exists public.study_tasks (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users (id) on delete cascade,
  title text not null,
  description text,
  is_completed boolean not null default false,
  created_at timestamptz not null default now(),
  completed_at timestamptz
);

create index if not exists study_tasks_user_idx
  on public.study_tasks (user_id, created_at desc);

alter table public.study_tasks enable row level security;

create policy "tasks: baca sendiri"
  on public.study_tasks for select
  using (auth.uid() = user_id);

create policy "tasks: tulis sendiri"
  on public.study_tasks for insert
  with check (auth.uid() = user_id);

create policy "tasks: update sendiri"
  on public.study_tasks for update
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

create policy "tasks: hapus sendiri"
  on public.study_tasks for delete
  using (auth.uid() = user_id);

-- ------------------------------------------------------------- user_settings
create table if not exists public.user_settings (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null unique references auth.users (id) on delete cascade,
  default_focus_duration int not null default 25,
  default_break_duration int not null default 5,
  selected_theme text not null default 'system',
  notifications_enabled boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

alter table public.user_settings enable row level security;

create policy "settings: baca sendiri"
  on public.user_settings for select
  using (auth.uid() = user_id);

create policy "settings: tulis sendiri"
  on public.user_settings for insert
  with check (auth.uid() = user_id);

create policy "settings: update sendiri"
  on public.user_settings for update
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

-- -------------------------------------------------------------- blocked_apps
-- Package name bersifat data perangkat, bukan katalog universal.
create table if not exists public.blocked_apps (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users (id) on delete cascade,
  package_name text not null,
  app_name text,
  is_blocked boolean not null default true,
  created_at timestamptz not null default now(),
  unique (user_id, package_name)
);

alter table public.blocked_apps enable row level security;

create policy "blocked: baca sendiri"
  on public.blocked_apps for select
  using (auth.uid() = user_id);

create policy "blocked: tulis sendiri"
  on public.blocked_apps for insert
  with check (auth.uid() = user_id);

create policy "blocked: update sendiri"
  on public.blocked_apps for update
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

create policy "blocked: hapus sendiri"
  on public.blocked_apps for delete
  using (auth.uid() = user_id);

-- Profil otomatis saat pengguna mendaftar.
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  insert into public.profiles (id, username)
  values (new.id, coalesce(new.raw_user_meta_data ->> 'name', 'Pelajar'))
  on conflict (id) do nothing;
  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();
