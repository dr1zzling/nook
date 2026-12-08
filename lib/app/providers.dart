import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as sb;

import '../core/data/local_store.dart';
import '../core/env.dart';
import '../core/utils/ids.dart';
import '../features/blocker/data/blocker_service.dart';
import '../features/focus/domain/focus_method.dart';
import '../features/focus/domain/focus_session.dart';
import '../features/recall/domain/recall_note.dart';
import '../features/settings/domain/user_settings.dart';
import '../features/stats/domain/stats.dart';
import '../features/subjects/domain/subject.dart';
import '../features/tasks/domain/study_task.dart';

final sharedPrefsProvider = Provider<SharedPreferences>(
  (ref) => throw StateError('sharedPrefsProvider harus di-override di main()'),
);

final localStoreProvider = Provider<LocalStore>(
  (ref) => LocalStore(ref.watch(sharedPrefsProvider)),
);

// ---------------------------------------------------------------- settings

final settingsProvider = NotifierProvider<SettingsNotifier, UserSettings>(SettingsNotifier.new);

class SettingsNotifier extends Notifier<UserSettings> {
  @override
  UserSettings build() => ref.watch(localStoreProvider).loadSettings();

  Future<void> update({
    int? defaultFocusMinutes,
    int? defaultBreakMinutes,
    int? defaultLongBreakMinutes,
    int? sessionsBeforeLongBreak,
    int? defaultSessions,
    bool? autoContinue,
    bool? notifications,
    double? soundVolume,
    String? themeMode,
    bool? blockerEnabled,
    int? sleepTimerMinutes,
    int? dailyTarget,
    bool? soundFollowsSession,
  }) async {
    state = state.copyWith(
      defaultFocusMinutes: defaultFocusMinutes,
      defaultBreakMinutes: defaultBreakMinutes,
      defaultLongBreakMinutes: defaultLongBreakMinutes,
      sessionsBeforeLongBreak: sessionsBeforeLongBreak,
      defaultSessions: defaultSessions,
      autoContinue: autoContinue,
      notifications: notifications,
      soundVolume: soundVolume,
      themeMode: themeMode,
      blockerEnabled: blockerEnabled,
      sleepTimerMinutes: sleepTimerMinutes,
      dailyTarget: dailyTarget,
      soundFollowsSession: soundFollowsSession,
    );
    await ref.read(localStoreProvider).saveSettings(state);
  }
}

// ------------------------------------------------------------------- auth

class NookUser {
  const NookUser({required this.id, required this.email, required this.name});

  final String id;
  final String email;
  final String name;

  String get initial {
    final source = name.trim().isEmpty ? email : name.trim();
    if (source.isEmpty) return 'N';
    return source.substring(0, 1).toUpperCase();
  }
}

class NookAuthState {
  const NookAuthState({this.user, this.localMode = false});

  final NookUser? user;
  final bool localMode;

  bool get signedIn => user != null;
}

class AuthFailure implements Exception {
  AuthFailure(this.message);
  final String message;
  @override
  String toString() => message;
}

final authProvider = NotifierProvider<AuthController, NookAuthState>(AuthController.new);

class AuthController extends Notifier<NookAuthState> {
  @override
  NookAuthState build() {
    final store = ref.watch(localStoreProvider);

    if (!Env.hasSupabase) {
      final local = store.localUser;
      if (local == null) return const NookAuthState(localMode: true);
      return NookAuthState(
        localMode: true,
        user: NookUser(
          id: local['id'] as String? ?? 'lokal',
          email: local['email'] as String? ?? 'lokal@nook.app',
          name: local['name'] as String? ?? 'Pelajar',
        ),
      );
    }

    final client = sb.Supabase.instance.client;
    final sub = client.auth.onAuthStateChange.listen((event) {
      state = NookAuthState(user: _mapUser(event.session?.user), localMode: false);
      _pullRemote();
    });
    ref.onDispose(sub.cancel);
    final initial = NookAuthState(user: _mapUser(client.auth.currentUser), localMode: false);
    Future<void>.microtask(_pullRemote);
    return initial;
  }

  /// Pulihkan data cloud setelah login / ganti perangkat. Sumber kebenaran
  /// tetap perangkat, jadi kegagalan jaringan tidak mengubah apa pun.
  void _pullRemote() {
    if (!Env.hasSupabase) return;
    final user = state.user;
    if (user == null || state.localMode) return;
    unawaited(ref.read(sessionsProvider.notifier).pull());
    unawaited(ref.read(subjectsProvider.notifier).pull());
    unawaited(ref.read(recallProvider.notifier).pull());
  }

  NookUser? _mapUser(sb.User? user) {
    if (user == null) return null;
    final meta = user.userMetadata ?? const {};
    final name = (meta['name'] ?? meta['username'] ?? user.email?.split('@').first ?? 'Pelajar') as String;
    return NookUser(id: user.id, email: user.email ?? '', name: name);
  }

  Future<void> signIn(String email, String password) async {
    if (!Env.hasSupabase) throw AuthFailure('Supabase belum dikonfigurasi.');
    try {
      final res = await sb.Supabase.instance.client.auth.signInWithPassword(
        email: email.trim(),
        password: password,
      );
      state = NookAuthState(user: _mapUser(res.user), localMode: false);
      _pullRemote();
    } catch (e) {
      throw AuthFailure(_friendly(e));
    }
  }

  /// Mengembalikan `true` bila sesi langsung aktif. `false` berarti akun
  /// dibuat tetapi masih menunggu verifikasi email.
  Future<bool> signUp(String name, String email, String password) async {
    if (!Env.hasSupabase) throw AuthFailure('Supabase belum dikonfigurasi.');
    try {
      final res = await sb.Supabase.instance.client.auth.signUp(
        email: email.trim(),
        password: password,
        data: {'name': name.trim()},
      );
      if (res.session == null) return false;
      if (res.user != null) {
        state = NookAuthState(user: _mapUser(res.user), localMode: false);
        unawaited(_ensureProfile(res.user!.id, name.trim()));
        _pullRemote();
      }
      return true;
    } catch (e) {
      throw AuthFailure(_friendly(e));
    }
  }

  Future<void> _ensureProfile(String id, String name) async {
    try {
      await sb.Supabase.instance.client.from('profiles').upsert({'id': id, 'username': name});
    } catch (_) {
      // Profil cloud bersifat best-effort; app tetap jalan tanpa baris profil.
    }
  }

  Future<void> resetPassword(String email) async {
    if (!Env.hasSupabase) throw AuthFailure('Supabase belum dikonfigurasi.');
    try {
      await sb.Supabase.instance.client.auth.resetPasswordForEmail(email.trim());
    } catch (e) {
      throw AuthFailure(_friendly(e));
    }
  }

  Future<void> continueLocal({String name = 'Pelajar'}) async {
    final user = {
      'id': 'lokal',
      'email': 'lokal@nook.app',
      'name': name.trim().isEmpty ? 'Pelajar' : name.trim(),
    };
    await ref.read(localStoreProvider).setLocalUser(user);
    state = NookAuthState(
      localMode: true,
      user: NookUser(id: user['id']!, email: user['email']!, name: user['name']!),
    );
  }

  Future<void> updateName(String name) async {
    final current = state.user;
    if (current == null) return;
    final clean = name.trim().isEmpty ? 'Pelajar' : name.trim();
    if (state.localMode) {
      await ref.read(localStoreProvider).setLocalUser({
        'id': current.id,
        'email': current.email,
        'name': clean,
      });
    } else {
      try {
        await sb.Supabase.instance.client.auth.updateUser(
          sb.UserAttributes(data: {'name': clean}),
        );
      } catch (_) {}
    }
    state = NookAuthState(
      localMode: state.localMode,
      user: NookUser(id: current.id, email: current.email, name: clean),
    );
  }

  Future<void> changePassword(String password) async {
    if (state.localMode || !Env.hasSupabase) {
      throw AuthFailure('Mode lokal tidak memakai password.');
    }
    try {
      await sb.Supabase.instance.client.auth.updateUser(sb.UserAttributes(password: password));
    } catch (e) {
      throw AuthFailure(_friendly(e));
    }
  }

  Future<void> signOut() async {
    if (!state.localMode && Env.hasSupabase) {
      try {
        await sb.Supabase.instance.client.auth.signOut();
      } catch (_) {}
    } else {
      await ref.read(localStoreProvider).setLocalUser(null);
    }
    state = NookAuthState(localMode: !Env.hasSupabase);
  }

  String _friendly(Object e) {
    if (e is sb.AuthException) {
      final m = e.message.toLowerCase();
      if (m.contains('invalid login')) return 'Email atau password salah.';
      if (m.contains('already registered') || m.contains('already been registered')) {
        return 'Email ini sudah terdaftar. Coba masuk.';
      }
      if (m.contains('password should be')) return 'Password minimal 6 karakter.';
      if (m.contains('rate limit') || m.contains('too many')) {
        return 'Terlalu banyak percobaan. Tunggu sebentar.';
      }
      if (m.contains('email not confirmed')) return 'Email belum dikonfirmasi. Cek kotak masukmu.';
      return e.message;
    }
    return 'Tidak bisa terhubung. Periksa koneksi lalu coba lagi.';
  }
}

// ------------------------------------------------------------------ tasks

final tasksProvider = NotifierProvider<TasksNotifier, List<StudyTask>>(TasksNotifier.new);

class TasksNotifier extends Notifier<List<StudyTask>> {
  @override
  List<StudyTask> build() => ref.watch(localStoreProvider).loadTasks();

  Future<void> add(String title, {String? note}) async {
    final clean = title.trim();
    if (clean.isEmpty) return;
    final task = StudyTask(
      id: newId(),
      title: clean,
      note: note?.trim().isEmpty ?? true ? null : note!.trim(),
      createdAt: DateTime.now(),
    );
    state = [...state, task];
    await _save();
    if (Env.hasSupabase) unawaited(_push(task));
  }

  Future<void> toggle(String id) async {
    state = state
        .map((t) => t.id == id
            ? t.copyWith(done: !t.done, completedAt: !t.done ? DateTime.now() : null)
            : t)
        .toList();
    await _save();
  }

  Future<void> edit(String id, String title, {String? note}) async {
    state = state
        .map((t) => t.id == id ? t.copyWith(title: title.trim(), note: note?.trim()) : t)
        .toList();
    await _save();
  }

  Future<void> delete(String id) async {
    state = state.where((t) => t.id != id).toList();
    await _save();
  }

  Future<void> _save() async {
    await ref.read(localStoreProvider).saveTasks(state);
  }

  Future<void> _push(StudyTask task) async {
    final auth = ref.read(authProvider);
    if (!auth.signedIn || auth.localMode || !isUuid(task.id)) return;
    try {
      final user = auth.user!;
      await sb.Supabase.instance.client.from('study_tasks').upsert({
        'id': task.id,
        'user_id': user.id,
        'title': task.title,
        'description': task.note,
        'is_completed': task.done,
        'created_at': task.createdAt.toIso8601String(),
        'completed_at': task.completedAt?.toIso8601String(),
      });
    } catch (_) {}
  }
}

// --------------------------------------------------------------- sessions

final sessionsProvider = NotifierProvider<SessionsNotifier, List<FocusSession>>(SessionsNotifier.new);

class SessionsNotifier extends Notifier<List<FocusSession>> {
  @override
  List<FocusSession> build() => ref.watch(localStoreProvider).loadSessions();

  Future<void> add(FocusSession session) async {
    state = [...state, session];
    await ref.read(localStoreProvider).saveSessions(state);
    final auth = ref.read(authProvider);
    if (Env.hasSupabase && auth.signedIn && !auth.localMode) {
      unawaited(_push(session, auth.user!.id));
    }
  }

  Future<void> clearAll() async {
    state = const [];
    await ref.read(localStoreProvider).saveSessions(const []);
  }

  Future<void> _push(FocusSession s, String userId) async {
    if (!isUuid(s.id)) return;
    try {
      await sb.Supabase.instance.client.from('focus_sessions').upsert({
        'id': s.id,
        'user_id': userId,
        'method': s.method,
        'focus_duration': (s.focusSeconds / 60).round(),
        'break_duration': (s.breakSeconds / 60).round(),
        'total_sessions': 1,
        'completed_sessions': s.completed ? 1 : 0,
        'status': s.completed
            ? 'completed'
            : (s.interrupted ? 'permission_revoked' : 'stopped'),
        'started_at': s.startedAt.toIso8601String(),
        'ended_at': s.endedAt.toIso8601String(),
        'subject_id': isUuid(s.subjectId ?? '') ? s.subjectId : null,
        'subject_name': s.subjectName,
        'task_id': s.taskId,
        'task_title': s.taskTitle,
      });
    } catch (_) {}
  }

  /// Ambil riwayat dari cloud lalu gabungkan dengan data lokal (by id).
  Future<void> pull() async {
    if (!Env.hasSupabase) return;
    final auth = ref.read(authProvider);
    final user = auth.user;
    if (user == null || auth.localMode) return;
    try {
      final rows = await sb.Supabase.instance.client
          .from('focus_sessions')
          .select()
          .eq('user_id', user.id)
          .order('ended_at', ascending: true);
      final merged = {for (final s in state) s.id: s};
      for (final raw in rows as List<dynamic>) {
        final row = raw as Map<String, dynamic>;
        final id = row['id'] as String?;
        final ended = DateTime.tryParse(row['ended_at']?.toString() ?? '');
        final started = DateTime.tryParse(row['started_at']?.toString() ?? '');
        if (id == null || ended == null || started == null) continue;
        final status = row['status'] as String? ?? 'completed';
        merged[id] = FocusSession(
          id: id,
          method: row['method'] as String? ?? 'pomodoro',
          focusSeconds: ((row['focus_duration'] as num?)?.toInt() ?? 0) * 60,
          breakSeconds: ((row['break_duration'] as num?)?.toInt() ?? 0) * 60,
          startedAt: started,
          endedAt: ended,
          completed: status == 'completed',
          interrupted: status == 'permission_revoked',
          subjectId: row['subject_id'] as String?,
          subjectName: row['subject_name'] as String?,
          taskId: row['task_id'] as String?,
          taskTitle: row['task_title'] as String?,
        );
      }
      final list = merged.values.toList()..sort((a, b) => a.endedAt.compareTo(b.endedAt));
      state = list;
      await ref.read(localStoreProvider).saveSessions(list);
    } catch (_) {
      // Offline atau skema lama: data lokal tetap dipakai.
    }
  }
}

// --------------------------------------------------------------- subjects

final subjectsProvider = NotifierProvider<SubjectsNotifier, List<Subject>>(SubjectsNotifier.new);

class SubjectsNotifier extends Notifier<List<Subject>> {
  @override
  List<Subject> build() => ref.watch(localStoreProvider).loadSubjects();

  Future<Subject?> add(String name, {int? color}) async {
    final clean = name.trim();
    if (clean.isEmpty) return null;
    final existing = state.where((s) => s.name.toLowerCase() == clean.toLowerCase());
    if (existing.isNotEmpty) return existing.first;

    final subject = Subject(
      id: newId(),
      name: clean,
      color: color ?? subjectPalette[state.length % subjectPalette.length],
      createdAt: DateTime.now(),
    );
    state = [...state, subject];
    await ref.read(localStoreProvider).saveSubjects(state);
    if (Env.hasSupabase) unawaited(_push(subject));
    return subject;
  }

  Future<void> remove(String id) async {
    state = state.where((s) => s.id != id).toList();
    await ref.read(localStoreProvider).saveSubjects(state);
    final auth = ref.read(authProvider);
    if (!Env.hasSupabase || !auth.signedIn || auth.localMode) return;
    try {
      await sb.Supabase.instance.client.from('subjects').delete().eq('id', id);
    } catch (_) {}
  }

  Future<void> _push(Subject subject) async {
    final auth = ref.read(authProvider);
    if (!auth.signedIn || auth.localMode) return;
    try {
      await sb.Supabase.instance.client.from('subjects').upsert({
        'id': subject.id,
        'user_id': auth.user!.id,
        'name': subject.name,
        'color': subject.color,
        'created_at': subject.createdAt.toIso8601String(),
      });
    } catch (_) {}
  }

  Future<void> pull() async {
    if (!Env.hasSupabase) return;
    final auth = ref.read(authProvider);
    final user = auth.user;
    if (user == null || auth.localMode) return;
    try {
      final rows = await sb.Supabase.instance.client.from('subjects').select().eq('user_id', user.id);
      final merged = {for (final s in state) s.id: s};
      for (final raw in rows as List<dynamic>) {
        final row = raw as Map<String, dynamic>;
        final id = row['id'] as String?;
        final name = row['name'] as String?;
        if (id == null || name == null) continue;
        merged[id] = Subject(
          id: id,
          name: name,
          color: (row['color'] as num?)?.toInt() ?? subjectPalette.first,
          createdAt: DateTime.tryParse(row['created_at']?.toString() ?? '') ?? DateTime.now(),
        );
      }
      final list = merged.values.toList()
        ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
      state = list;
      await ref.read(localStoreProvider).saveSubjects(list);
    } catch (_) {}
  }
}

// ------------------------------------------------------------ recall notes

final recallProvider = NotifierProvider<RecallNotifier, List<RecallNote>>(RecallNotifier.new);

class RecallNotifier extends Notifier<List<RecallNote>> {
  @override
  List<RecallNote> build() => ref.watch(localStoreProvider).loadRecallNotes();

  Future<RecallNote?> add({
    required String content,
    String? sessionId,
    String? subjectName,
  }) async {
    final clean = content.trim();
    if (clean.isEmpty) return null;
    final note = RecallNote(
      id: newId(),
      sessionId: sessionId,
      subjectName: subjectName,
      content: clean,
      createdAt: DateTime.now(),
    );
    state = [...state, note];
    await ref.read(localStoreProvider).saveRecallNotes(state);
    if (Env.hasSupabase) unawaited(_push(note));
    return note;
  }

  RecallNote? forSession(String? sessionId) {
    if (sessionId == null) return null;
    for (final note in state.reversed) {
      if (note.sessionId == sessionId) return note;
    }
    return null;
  }

  Future<void> _push(RecallNote note) async {
    final auth = ref.read(authProvider);
    if (!auth.signedIn || auth.localMode) return;
    try {
      await sb.Supabase.instance.client.from('recall_notes').upsert({
        'id': note.id,
        'user_id': auth.user!.id,
        'session_id': isUuid(note.sessionId ?? '') ? note.sessionId : null,
        'subject_name': note.subjectName,
        'content': note.content,
        'created_at': note.createdAt.toIso8601String(),
      });
    } catch (_) {}
  }

  Future<void> pull() async {
    if (!Env.hasSupabase) return;
    final auth = ref.read(authProvider);
    final user = auth.user;
    if (user == null || auth.localMode) return;
    try {
      final rows = await sb.Supabase.instance.client.from('recall_notes').select().eq('user_id', user.id);
      final merged = {for (final n in state) n.id: n};
      for (final raw in rows as List<dynamic>) {
        final row = raw as Map<String, dynamic>;
        final id = row['id'] as String?;
        final content = row['content'] as String?;
        if (id == null || content == null) continue;
        merged[id] = RecallNote(
          id: id,
          sessionId: row['session_id'] as String?,
          subjectName: row['subject_name'] as String?,
          content: content,
          createdAt: DateTime.tryParse(row['created_at']?.toString() ?? '') ?? DateTime.now(),
        );
      }
      final list = merged.values.toList()..sort((a, b) => a.createdAt.compareTo(b.createdAt));
      state = list;
      await ref.read(localStoreProvider).saveRecallNotes(list);
    } catch (_) {}
  }
}

final statsProvider = Provider<Stats>((ref) {
  return Stats.from(ref.watch(sessionsProvider), DateTime.now());
});

// ---------------------------------------------------------------- blocker

class BlockerState {
  const BlockerState({
    this.status = BlockerStatus.unsupported,
    this.blocked = const {},
    this.allowlist = const {},
    this.apps = const [],
    this.loadingApps = false,
    this.appsLoaded = false,
  });

  final BlockerStatus status;
  final Set<String> blocked;
  final Set<String> allowlist;
  final List<InstalledApp> apps;
  final bool loadingApps;
  final bool appsLoaded;

  BlockerState copyWith({
    BlockerStatus? status,
    Set<String>? blocked,
    Set<String>? allowlist,
    List<InstalledApp>? apps,
    bool? loadingApps,
    bool? appsLoaded,
  }) =>
      BlockerState(
        status: status ?? this.status,
        blocked: blocked ?? this.blocked,
        allowlist: allowlist ?? this.allowlist,
        apps: apps ?? this.apps,
        loadingApps: loadingApps ?? this.loadingApps,
        appsLoaded: appsLoaded ?? this.appsLoaded,
      );
}

final blockerProvider = NotifierProvider<BlockerController, BlockerState>(BlockerController.new);

class BlockerController extends Notifier<BlockerState> {
  final BlockerService _service = const BlockerService();

  @override
  BlockerState build() {
    final store = ref.watch(localStoreProvider);
    final initial = BlockerState(
      blocked: store.loadBlocked().toSet(),
      allowlist: store.loadAllowlist().toSet(),
    );
    Future<void>.microtask(() async {
      await _service.setBlocked(initial.blocked.toList());
      await _service.setAllowlist(initial.allowlist.toList());
      final status = await _service.status();
      state = state.copyWith(status: status);
    });
    return initial;
  }

  Future<void> refresh() async {
    final status = await _service.status();
    state = state.copyWith(status: status);
  }

  Future<void> loadApps() async {
    if (state.loadingApps || state.appsLoaded) return;
    state = state.copyWith(loadingApps: true);
    final apps = await _service.installedApps();
    state = state.copyWith(apps: apps, loadingApps: false, appsLoaded: true);
  }

  Future<void> toggleBlocked(String packageName) async {
    final next = {...state.blocked};
    if (!next.remove(packageName)) next.add(packageName);
    state = state.copyWith(blocked: next);
    await ref.read(localStoreProvider).saveBlocked(next.toList());
    await _service.setBlocked(next.toList());
  }

  Future<void> toggleAllowed(String packageName) async {
    final next = {...state.allowlist};
    if (!next.remove(packageName)) next.add(packageName);
    state = state.copyWith(allowlist: next);
    await ref.read(localStoreProvider).saveAllowlist(next.toList());
    await _service.setAllowlist(next.toList());
  }

  Future<void> openSettings() => _service.openAccessibilitySettings();

  Future<void> openBatterySettings() => _service.openBatteryOptimizationSettings();
}

// ------------------------------------------------------------- app state

final onboardingProvider = NotifierProvider<OnboardingNotifier, bool>(OnboardingNotifier.new);

class OnboardingNotifier extends Notifier<bool> {
  @override
  bool build() => ref.watch(localStoreProvider).onboardingDone;

  Future<void> complete() async {
    await ref.read(localStoreProvider).setOnboardingDone();
    state = true;
  }
}

final pendingMethodProvider = NotifierProvider<PendingMethod, FocusMethod?>(PendingMethod.new);

class PendingMethod extends Notifier<FocusMethod?> {
  @override
  FocusMethod? build() => null;

  void set(FocusMethod? method) => state = method;
}
