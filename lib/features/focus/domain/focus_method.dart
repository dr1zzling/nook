import '../../settings/domain/user_settings.dart';

enum FocusMethod { pomodoro, fiftyTwo, flowtime, deepWork, custom }

extension FocusMethodX on FocusMethod {
  String get id => name;

  String get label => switch (this) {
        FocusMethod.pomodoro => 'Pomodoro',
        FocusMethod.fiftyTwo => '52 / 17',
        FocusMethod.flowtime => 'Flowtime',
        FocusMethod.deepWork => 'Deep Work',
        FocusMethod.custom => 'Custom',
      };

  String get tagline => switch (this) {
        FocusMethod.pomodoro => '25 menit fokus, 5 menit jeda',
        FocusMethod.fiftyTwo => 'Siklus panjang ala produktivitas',
        FocusMethod.flowtime => 'Fokus sampai kamu merasa selesai',
        FocusMethod.deepWork => '90 menit tanpa gangguan',
        FocusMethod.custom => 'Atur ritmemu sendiri',
      };

  static FocusMethod fromId(String id) =>
      FocusMethod.values.firstWhere((m) => m.name == id, orElse: () => FocusMethod.pomodoro);
}

class FocusPreset {
  const FocusPreset({
    required this.method,
    required this.focusMinutes,
    required this.breakMinutes,
    required this.longBreakMinutes,
    required this.sessionsBeforeLongBreak,
    required this.totalFocus,
    this.countUp = false,
  });

  final FocusMethod method;

  /// 0 berarti timer menghitung naik (Flowtime).
  final int focusMinutes;
  final int breakMinutes;
  final int longBreakMinutes;
  final int sessionsBeforeLongBreak;
  final int totalFocus;
  final bool countUp;

  Duration get focus => Duration(minutes: focusMinutes);
  Duration get rest => Duration(minutes: breakMinutes);
  Duration get longRest => Duration(minutes: longBreakMinutes);
}

FocusPreset presetFor(FocusMethod method, UserSettings s) {
  switch (method) {
    case FocusMethod.pomodoro:
      return const FocusPreset(
        method: FocusMethod.pomodoro,
        focusMinutes: 25,
        breakMinutes: 5,
        longBreakMinutes: 15,
        sessionsBeforeLongBreak: 4,
        totalFocus: 4,
      );
    case FocusMethod.fiftyTwo:
      return const FocusPreset(
        method: FocusMethod.fiftyTwo,
        focusMinutes: 52,
        breakMinutes: 17,
        longBreakMinutes: 0,
        sessionsBeforeLongBreak: 0,
        totalFocus: 3,
      );
    case FocusMethod.flowtime:
      return FocusPreset(
        method: FocusMethod.flowtime,
        focusMinutes: 0,
        breakMinutes: s.defaultBreakMinutes,
        longBreakMinutes: 0,
        sessionsBeforeLongBreak: 0,
        totalFocus: 1,
        countUp: true,
      );
    case FocusMethod.deepWork:
      return const FocusPreset(
        method: FocusMethod.deepWork,
        focusMinutes: 90,
        breakMinutes: 20,
        longBreakMinutes: 0,
        sessionsBeforeLongBreak: 0,
        totalFocus: 2,
      );
    case FocusMethod.custom:
      return FocusPreset(
        method: FocusMethod.custom,
        focusMinutes: s.defaultFocusMinutes,
        breakMinutes: s.defaultBreakMinutes,
        longBreakMinutes: s.defaultLongBreakMinutes,
        sessionsBeforeLongBreak: s.sessionsBeforeLongBreak,
        totalFocus: s.defaultSessions,
      );
  }
}
