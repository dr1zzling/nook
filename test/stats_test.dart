import 'package:flutter_test/flutter_test.dart';
import 'package:nook/features/focus/domain/focus_method.dart';
import 'package:nook/features/focus/domain/focus_session.dart';
import 'package:nook/features/settings/domain/user_settings.dart';
import 'package:nook/features/stats/domain/stats.dart';

FocusSession _session(
  DateTime endedAt, {
  int minutes = 25,
  String method = 'pomodoro',
  String? subject,
}) =>
    FocusSession(
      id: endedAt.microsecondsSinceEpoch.toString(),
      method: method,
      focusSeconds: minutes * 60,
      breakSeconds: 0,
      startedAt: endedAt.subtract(Duration(minutes: minutes)),
      endedAt: endedAt,
      subjectName: subject,
    );

void main() {
  group('Stats', () {
    test('menghitung hari ini, minggu ini, dan streak', () {
      final now = DateTime(2026, 3, 10, 18); // Selasa
      final sessions = [
        _session(DateTime(2026, 3, 10, 9), subject: 'Matematika'),
        _session(DateTime(2026, 3, 10, 11), minutes: 50, method: 'deepWork', subject: 'Fisika'),
        _session(DateTime(2026, 3, 9, 20), subject: 'Matematika'),
        _session(DateTime(2026, 3, 8, 15), minutes: 30, method: 'fiftyTwo'),
        _session(DateTime(2026, 3, 4, 15)),
        _session(DateTime(2026, 2, 25, 15)),
      ];

      final stats = Stats.from(sessions, now);

      expect(stats.todaySessions, 2);
      expect(stats.todayMinutes, 75);
      expect(stats.streakDays, 3);
      expect(stats.last7.length, 7);
      expect(stats.last7.last.minutes, 75);
      expect(stats.byMethod['deepWork'], 50 * 60);
      expect(stats.bySubject['Matematika'], 50 * 60);
      expect(stats.bySubject['Fisika'], 50 * 60);
      expect(stats.bySubject['Tanpa mata pelajaran'], 80 * 60);
      expect(stats.monthSessions, 5);
      expect(stats.monthMinutes, 25 + 50 + 25 + 30 + 25);
      expect(stats.totalSessions, 6);
    });

    test('streak tetap dihitung bila hari ini belum ada sesi', () {
      final now = DateTime(2026, 3, 10, 8);
      final sessions = [
        _session(DateTime(2026, 3, 9, 20)),
        _session(DateTime(2026, 3, 8, 20)),
      ];

      final stats = Stats.from(sessions, now);

      expect(stats.todaySessions, 0);
      expect(stats.streakDays, 2);
    });

    test('data kosong menghasilkan nol, bukan error', () {
      final stats = Stats.from(const [], DateTime(2026, 3, 10));
      expect(stats.todayMinutes, 0);
      expect(stats.streakDays, 0);
      expect(stats.averageMinutes, 0);
    });
  });

  group('Preset fokus', () {
    const settings = UserSettings(defaultFocusMinutes: 40, defaultBreakMinutes: 8);

    test('pomodoro 25/5 dengan 4 blok', () {
      final preset = presetFor(FocusMethod.pomodoro, settings);
      expect(preset.focusMinutes, 25);
      expect(preset.breakMinutes, 5);
      expect(preset.totalFocus, 4);
      expect(preset.countUp, isFalse);
    });

    test('flowtime menghitung naik', () {
      final preset = presetFor(FocusMethod.flowtime, settings);
      expect(preset.countUp, isTrue);
      expect(preset.totalFocus, 1);
      expect(preset.breakMinutes, 8);
    });

    test('custom memakai setting pengguna', () {
      final preset = presetFor(FocusMethod.custom, settings);
      expect(preset.focusMinutes, 40);
      expect(preset.breakMinutes, 8);
    });
  });
}
