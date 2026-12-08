import 'dart:ui';

/// Format durasi ke "25:00" / "1:05:00".
String clock(Duration d) {
  final total = d.isNegative ? Duration.zero : d;
  final h = total.inHours;
  final m = total.inMinutes.remainder(60);
  final s = total.inSeconds.remainder(60);
  final mm = h > 0 ? m.toString().padLeft(2, '0') : m.toString();
  final ss = s.toString().padLeft(2, '0');
  return h > 0 ? '$h:$mm:$ss' : '$mm:$ss';
}

/// "1j 20m" untuk ringkasan.
String humanDuration(Duration d) {
  final total = d.isNegative ? Duration.zero : d;
  final h = total.inHours;
  final m = total.inMinutes.remainder(60);
  if (h > 0 && m > 0) return '${h}j ${m}m';
  if (h > 0) return '${h}j';
  if (m > 0) return '${m}m';
  return '${total.inSeconds}s';
}

String dayKey(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

const _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
  'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
];

const _days = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];

String shortDate(DateTime d) => '${d.day} ${_months[d.month - 1]}';
String weekdayShort(DateTime d) => _days[d.weekday - 1];

String greeting(DateTime now) {
  if (now.hour < 11) return 'Selamat pagi';
  if (now.hour < 15) return 'Selamat siang';
  if (now.hour < 19) return 'Selamat sore';
  return 'Selamat malam';
}

/// Angka gaya tabular supaya timer tidak "goyang".
const tabularFigures = [FontFeature.tabularFigures()];
