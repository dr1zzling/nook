-- Nook MVP: mata pelajaran dan catatan active recall.

-- ---------------------------------------------------- kolom baru di sesi
alter table public.focus_sessions
  add column if not exists subject_id uuid,
  add column if not exists subject_name text,
  add column if not exists task_id text,
  add column if not exists task_title text;

comment on column public.focus_sessions.status is
  'completed, stopped, permission_revoked, atau interrupted';

-- ---------------------------------------------------------------- subjects
create table if not exists public.subjects (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users (id) on delete cascade,
  name text not null,
  color bigint,
  created_at timestamptz not null default now(),
  unique (user_id, name)
);

create index if not exists subjects_user_idx
  on public.subjects (user_id, name);

alter table public.subjects enable row level security;

drop policy if exists "subjects: baca sendiri" on public.subjects;
create policy "subjects: baca sendiri"
  on public.subjects for select
  using (auth.uid() = user_id);

drop policy if exists "subjects: tulis sendiri" on public.subjects;
create policy "subjects: tulis sendiri"
  on public.subjects for insert
  with check (auth.uid() = user_id);

drop policy if exists "subjects: update sendiri" on public.subjects;
create policy "subjects: update sendiri"
  on public.subjects for update
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

drop policy if exists "subjects: hapus sendiri" on public.subjects;
create policy "subjects: hapus sendiri"
  on public.subjects for delete
  using (auth.uid() = user_id);

-- ------------------------------------------------------------ recall_notes
create table if not exists public.recall_notes (
  id uuid primary key default gen_random_uuid(),
  session_id uuid references public.focus_sessions (id) on delete set null,
  user_id uuid not null references auth.users (id) on delete cascade,
  subject_name text,
  content text not null,
  created_at timestamptz not null default now()
);

create index if not exists recall_notes_user_idx
  on public.recall_notes (user_id, created_at desc);

alter table public.recall_notes enable row level security;

drop policy if exists "recall: baca sendiri" on public.recall_notes;
create policy "recall: baca sendiri"
  on public.recall_notes for select
  using (auth.uid() = user_id);

drop policy if exists "recall: tulis sendiri" on public.recall_notes;
create policy "recall: tulis sendiri"
  on public.recall_notes for insert
  with check (auth.uid() = user_id);

drop policy if exists "recall: update sendiri" on public.recall_notes;
create policy "recall: update sendiri"
  on public.recall_notes for update
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

drop policy if exists "recall: hapus sendiri" on public.recall_notes;
create policy "recall: hapus sendiri"
  on public.recall_notes for delete
  using (auth.uid() = user_id);
