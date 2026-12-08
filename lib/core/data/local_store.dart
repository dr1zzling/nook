import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../features/focus/domain/focus_session.dart';
import '../../features/recall/domain/recall_note.dart';
import '../../features/settings/domain/user_settings.dart';
import '../../features/subjects/domain/subject.dart';
import '../../features/tasks/domain/study_task.dart';

/// Penyimpanan lokal berbasis JSON di SharedPreferences.
/// Cukup untuk volume MVP (ribuan baris). Ganti ke sqflite bila perlu query kompleks.
class LocalStore {
  LocalStore(this._prefs);

  final SharedPreferences _prefs;

  static const _sessionsKey = 'nook.sessions.v1';
  static const _tasksKey = 'nook.tasks.v1';
  static const _settingsKey = 'nook.settings.v1';
  static const _timerKey = 'nook.timer.v1';
  static const _onboardingKey = 'nook.onboarding.v1';
  static const _localUserKey = 'nook.local_user.v1';
  static const _blockedKey = 'nook.blocked.v1';
  static const _allowlistKey = 'nook.allowlist.v1';
  static const _subjectsKey = 'nook.subjects.v1';
  static const _recallKey = 'nook.recall.v1';

  List<FocusSession> loadSessions() {
    final raw = _prefs.getString(_sessionsKey);
    if (raw == null) return [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list.map((e) => FocusSession.fromJson(e as Map<String, dynamic>)).toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveSessions(List<FocusSession> sessions) =>
      _prefs.setString(_sessionsKey, jsonEncode(sessions.map((s) => s.toJson()).toList()));

  List<StudyTask> loadTasks() {
    final raw = _prefs.getString(_tasksKey);
    if (raw == null) return [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list.map((e) => StudyTask.fromJson(e as Map<String, dynamic>)).toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveTasks(List<StudyTask> tasks) =>
      _prefs.setString(_tasksKey, jsonEncode(tasks.map((t) => t.toJson()).toList()));

  UserSettings loadSettings() {
    final raw = _prefs.getString(_settingsKey);
    if (raw == null) return const UserSettings();
    try {
      return UserSettings.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return const UserSettings();
    }
  }

  Future<void> saveSettings(UserSettings settings) =>
      _prefs.setString(_settingsKey, jsonEncode(settings.toJson()));

  Map<String, dynamic>? loadTimer() {
    final raw = _prefs.getString(_timerKey);
    if (raw == null) return null;
    try {
      return jsonDecode(raw) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }

  Future<void> saveTimer(Map<String, dynamic>? value) async {
    if (value == null) {
      await _prefs.remove(_timerKey);
    } else {
      await _prefs.setString(_timerKey, jsonEncode(value));
    }
  }

  bool get onboardingDone => _prefs.getBool(_onboardingKey) ?? false;
  Future<void> setOnboardingDone() => _prefs.setBool(_onboardingKey, true);

  Map<String, dynamic>? get localUser {
    final raw = _prefs.getString(_localUserKey);
    if (raw == null) return null;
    try {
      return jsonDecode(raw) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }

  Future<void> setLocalUser(Map<String, dynamic>? user) async {
    if (user == null) {
      await _prefs.remove(_localUserKey);
    } else {
      await _prefs.setString(_localUserKey, jsonEncode(user));
    }
  }

  List<String> loadBlocked() => _prefs.getStringList(_blockedKey) ?? [];
  Future<void> saveBlocked(List<String> packages) => _prefs.setStringList(_blockedKey, packages);

  List<String> loadAllowlist() => _prefs.getStringList(_allowlistKey) ?? [];
  Future<void> saveAllowlist(List<String> packages) => _prefs.setStringList(_allowlistKey, packages);

  List<Subject> loadSubjects() {
    final raw = _prefs.getString(_subjectsKey);
    if (raw == null) return [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list.map((e) => Subject.fromJson(e as Map<String, dynamic>)).toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveSubjects(List<Subject> subjects) =>
      _prefs.setString(_subjectsKey, jsonEncode(subjects.map((s) => s.toJson()).toList()));

  List<RecallNote> loadRecallNotes() {
    final raw = _prefs.getString(_recallKey);
    if (raw == null) return [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list.map((e) => RecallNote.fromJson(e as Map<String, dynamic>)).toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveRecallNotes(List<RecallNote> notes) =>
      _prefs.setString(_recallKey, jsonEncode(notes.map((n) => n.toJson()).toList()));
}
