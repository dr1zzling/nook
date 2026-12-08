-- Optimasi RLS: panggil auth.uid() sekali per query, bukan per baris.
-- Kebijakan lama dibuat di 0001/0002; versi ini menggantikannya.

drop policy if exists "profiles: baca sendiri" on public.profiles;
create policy "profiles: baca sendiri"
  on public.profiles for select to authenticated
  using ((select auth.uid()) = id);

drop policy if exists "profiles: ubah sendiri" on public.profiles;
create policy "profiles: ubah sendiri"
  on public.profiles for insert to authenticated
  with check ((select auth.uid()) = id);

drop policy if exists "profiles: update sendiri" on public.profiles;
create policy "profiles: update sendiri"
  on public.profiles for update to authenticated
  using ((select auth.uid()) = id)
  with check ((select auth.uid()) = id);

drop policy if exists "sessions: baca sendiri" on public.focus_sessions;
create policy "sessions: baca sendiri"
  on public.focus_sessions for select to authenticated
  using ((select auth.uid()) = user_id);

drop policy if exists "sessions: tulis sendiri" on public.focus_sessions;
create policy "sessions: tulis sendiri"
  on public.focus_sessions for insert to authenticated
  with check ((select auth.uid()) = user_id);

drop policy if exists "sessions: update sendiri" on public.focus_sessions;
create policy "sessions: update sendiri"
  on public.focus_sessions for update to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

drop policy if exists "sessions: hapus sendiri" on public.focus_sessions;
create policy "sessions: hapus sendiri"
  on public.focus_sessions for delete to authenticated
  using ((select auth.uid()) = user_id);

drop policy if exists "tasks: baca sendiri" on public.study_tasks;
create policy "tasks: baca sendiri"
  on public.study_tasks for select to authenticated
  using ((select auth.uid()) = user_id);

drop policy if exists "tasks: tulis sendiri" on public.study_tasks;
create policy "tasks: tulis sendiri"
  on public.study_tasks for insert to authenticated
  with check ((select auth.uid()) = user_id);

drop policy if exists "tasks: update sendiri" on public.study_tasks;
create policy "tasks: update sendiri"
  on public.study_tasks for update to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

drop policy if exists "tasks: hapus sendiri" on public.study_tasks;
create policy "tasks: hapus sendiri"
  on public.study_tasks for delete to authenticated
  using ((select auth.uid()) = user_id);

drop policy if exists "settings: baca sendiri" on public.user_settings;
create policy "settings: baca sendiri"
  on public.user_settings for select to authenticated
  using ((select auth.uid()) = user_id);

drop policy if exists "settings: tulis sendiri" on public.user_settings;
create policy "settings: tulis sendiri"
  on public.user_settings for insert to authenticated
  with check ((select auth.uid()) = user_id);

drop policy if exists "settings: update sendiri" on public.user_settings;
create policy "settings: update sendiri"
  on public.user_settings for update to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

drop policy if exists "blocked: baca sendiri" on public.blocked_apps;
create policy "blocked: baca sendiri"
  on public.blocked_apps for select to authenticated
  using ((select auth.uid()) = user_id);

drop policy if exists "blocked: tulis sendiri" on public.blocked_apps;
create policy "blocked: tulis sendiri"
  on public.blocked_apps for insert to authenticated
  with check ((select auth.uid()) = user_id);

drop policy if exists "blocked: update sendiri" on public.blocked_apps;
create policy "blocked: update sendiri"
  on public.blocked_apps for update to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

drop policy if exists "blocked: hapus sendiri" on public.blocked_apps;
create policy "blocked: hapus sendiri"
  on public.blocked_apps for delete to authenticated
  using ((select auth.uid()) = user_id);

drop policy if exists "subjects: baca sendiri" on public.subjects;
create policy "subjects: baca sendiri"
  on public.subjects for select to authenticated
  using ((select auth.uid()) = user_id);

drop policy if exists "subjects: tulis sendiri" on public.subjects;
create policy "subjects: tulis sendiri"
  on public.subjects for insert to authenticated
  with check ((select auth.uid()) = user_id);

drop policy if exists "subjects: update sendiri" on public.subjects;
create policy "subjects: update sendiri"
  on public.subjects for update to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

drop policy if exists "subjects: hapus sendiri" on public.subjects;
create policy "subjects: hapus sendiri"
  on public.subjects for delete to authenticated
  using ((select auth.uid()) = user_id);

drop policy if exists "recall: baca sendiri" on public.recall_notes;
create policy "recall: baca sendiri"
  on public.recall_notes for select to authenticated
  using ((select auth.uid()) = user_id);

drop policy if exists "recall: tulis sendiri" on public.recall_notes;
create policy "recall: tulis sendiri"
  on public.recall_notes for insert to authenticated
  with check ((select auth.uid()) = user_id);

drop policy if exists "recall: update sendiri" on public.recall_notes;
create policy "recall: update sendiri"
  on public.recall_notes for update to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

drop policy if exists "recall: hapus sendiri" on public.recall_notes;
create policy "recall: hapus sendiri"
  on public.recall_notes for delete to authenticated
  using ((select auth.uid()) = user_id);

-- FK session_id belum punya index penutup.
create index if not exists recall_notes_session_idx
  on public.recall_notes (session_id);
