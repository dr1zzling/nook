import '../../focus/domain/focus_session.dart';
import '../../focus/domain/focus_method.dart';
import '../../../core/utils/formatters.dart';

class DayStat {
  const DayStat(this.day, this.seconds, this.sessions);
  final DateTime day;
  final int seconds;
  final int sessions;

  int get minutes => (seconds / 60).round();
}

class Stats {
  const Stats({
    required this.todaySeconds,
    required this.todaySessions,
    required this.weekSeconds,
    required this.weekSessions,
    required this.monthSeconds,
    required this.monthSessions,
    required this.streakDays,
    required this.last7,
    required this.byMethod,
    required this.bySubject,
    required this.totalSessions,
    required this.totalSeconds,
  });

  final int todaySeconds;
  final int todaySessions;
  final int weekSeconds;
  final int weekSessions;
  final int monthSeconds;
  final int monthSessions;
  final int streakDays;
  final List<DayStat> last7;
  final Map<String, int> byMethod;
  final Map<String, int> bySubject;
  final int totalSessions;
  final int totalSeconds;

  int get todayMinutes => (todaySeconds / 60).round();
  int get weekMinutes => (weekSeconds / 60).round();
  int get monthMinutes => (monthSeconds / 60).round();

  /// Rata-rata menit per hari aktif dalam 7 hari terakhir.
  int get averageMinutes {
    final active = last7.where((d) => d.seconds > 0).length;
    if (active == 0) return 0;
    final sum = last7.fold<int>(0, (a, d) => a + d.seconds);
    return (sum / 60 / active).round();
  }

  factory Stats.from(List<FocusSession> all, DateTime now) {
    final done = all.where((s) => s.completed).toList()
      ..sort((a, b) => b.endedAt.compareTo(a.endedAt));

    final today = DateTime(now.year, now.month, now.day);
    final weekStart = today.subtract(Duration(days: today.weekday - 1));
    final monthStart = DateTime(now.year, now.month);

    var todaySeconds = 0;
    var todaySessions = 0;
    var weekSeconds = 0;
    var weekSessions = 0;
    var monthSeconds = 0;
    var monthSessions = 0;
    final byDay = <String, List<int>>{};
    final byMethod = <String, int>{};
    final bySubject = <String, int>{};
    var totalSeconds = 0;

    for (final s in done) {
      final day = DateTime(s.endedAt.year, s.endedAt.month, s.endedAt.day);
      final key = dayKey(day);
      final bucket = byDay.putIfAbsent(key, () => [0, 0]);
      bucket[0] += s.focusSeconds;
      bucket[1] += 1;
      totalSeconds += s.focusSeconds;

      if (day == today) {
        todaySeconds += s.focusSeconds;
        todaySessions += 1;
      }
      if (!day.isBefore(weekStart) && !day.isAfter(today)) {
        weekSeconds += s.focusSeconds;
        weekSessions += 1;
      }
      if (!day.isBefore(monthStart) && !day.isAfter(today)) {
        monthSeconds += s.focusSeconds;
        monthSessions += 1;
      }
      byMethod[s.method] = (byMethod[s.method] ?? 0) + s.focusSeconds;
      final subject = (s.subjectName ?? '').trim();
      final subjectKey = subject.isEmpty ? 'Tanpa mata pelajaran' : subject;
      bySubject[subjectKey] = (bySubject[subjectKey] ?? 0) + s.focusSeconds;
    }

    final last7 = <DayStat>[];
    for (var i = 6; i >= 0; i--) {
      final day = today.subtract(Duration(days: i));
      final bucket = byDay[dayKey(day)];
      last7.add(DayStat(day, bucket?[0] ?? 0, bucket?[1] ?? 0));
    }

    var streak = 0;
    var cursor = today;
    if ((byDay[dayKey(today)]?[1] ?? 0) == 0) {
      cursor = today.subtract(const Duration(days: 1));
    }
    while ((byDay[dayKey(cursor)]?[1] ?? 0) > 0) {
      streak += 1;
      cursor = cursor.subtract(const Duration(days: 1));
    }

    return Stats(
      todaySeconds: todaySeconds,
      todaySessions: todaySessions,
      weekSeconds: weekSeconds,
      weekSessions: weekSessions,
      monthSeconds: monthSeconds,
      monthSessions: monthSessions,
      streakDays: streak,
      last7: last7,
      byMethod: byMethod,
      bySubject: bySubject,
      totalSessions: done.length,
      totalSeconds: totalSeconds,
    );
  }

  static String methodLabel(String id) => FocusMethodX.fromId(id).label;
}
