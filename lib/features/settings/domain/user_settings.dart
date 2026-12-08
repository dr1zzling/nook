class UserSettings {
  const UserSettings({
    this.defaultFocusMinutes = 25,
    this.defaultBreakMinutes = 5,
    this.defaultLongBreakMinutes = 15,
    this.sessionsBeforeLongBreak = 4,
    this.defaultSessions = 4,
    this.autoContinue = true,
    this.notifications = true,
    this.soundVolume = 0.55,
    this.themeMode = 'system',
    this.blockerEnabled = true,
    this.sleepTimerMinutes = 0,
    this.dailyTarget = 4,
    this.soundFollowsSession = true,
  });

  final int defaultFocusMinutes;
  final int defaultBreakMinutes;
  final int defaultLongBreakMinutes;
  final int sessionsBeforeLongBreak;
  final int defaultSessions;
  final bool autoContinue;
  final bool notifications;
  final double soundVolume;
  final String themeMode;
  final bool blockerEnabled;
  final int sleepTimerMinutes;
  final int dailyTarget;
  final bool soundFollowsSession;

  UserSettings copyWith({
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
  }) =>
      UserSettings(
        defaultFocusMinutes: defaultFocusMinutes ?? this.defaultFocusMinutes,
        defaultBreakMinutes: defaultBreakMinutes ?? this.defaultBreakMinutes,
        defaultLongBreakMinutes: defaultLongBreakMinutes ?? this.defaultLongBreakMinutes,
        sessionsBeforeLongBreak: sessionsBeforeLongBreak ?? this.sessionsBeforeLongBreak,
        defaultSessions: defaultSessions ?? this.defaultSessions,
        autoContinue: autoContinue ?? this.autoContinue,
        notifications: notifications ?? this.notifications,
        soundVolume: soundVolume ?? this.soundVolume,
        themeMode: themeMode ?? this.themeMode,
        blockerEnabled: blockerEnabled ?? this.blockerEnabled,
        sleepTimerMinutes: sleepTimerMinutes ?? this.sleepTimerMinutes,
        dailyTarget: dailyTarget ?? this.dailyTarget,
        soundFollowsSession: soundFollowsSession ?? this.soundFollowsSession,
      );

  Map<String, dynamic> toJson() => {
        'default_focus_minutes': defaultFocusMinutes,
        'default_break_minutes': defaultBreakMinutes,
        'default_long_break_minutes': defaultLongBreakMinutes,
        'sessions_before_long_break': sessionsBeforeLongBreak,
        'default_sessions': defaultSessions,
        'auto_continue': autoContinue,
        'notifications': notifications,
        'sound_volume': soundVolume,
        'theme_mode': themeMode,
        'blocker_enabled': blockerEnabled,
        'sleep_timer_minutes': sleepTimerMinutes,
        'daily_target': dailyTarget,
        'sound_follows_session': soundFollowsSession,
      };

  factory UserSettings.fromJson(Map<String, dynamic> json) => UserSettings(
        defaultFocusMinutes: (json['default_focus_minutes'] as num?)?.toInt() ?? 25,
        defaultBreakMinutes: (json['default_break_minutes'] as num?)?.toInt() ?? 5,
        defaultLongBreakMinutes: (json['default_long_break_minutes'] as num?)?.toInt() ?? 15,
        sessionsBeforeLongBreak: (json['sessions_before_long_break'] as num?)?.toInt() ?? 4,
        defaultSessions: (json['default_sessions'] as num?)?.toInt() ?? 4,
        autoContinue: json['auto_continue'] as bool? ?? true,
        notifications: json['notifications'] as bool? ?? true,
        soundVolume: (json['sound_volume'] as num?)?.toDouble() ?? 0.55,
        themeMode: json['theme_mode'] as String? ?? 'system',
        blockerEnabled: json['blocker_enabled'] as bool? ?? true,
        sleepTimerMinutes: (json['sleep_timer_minutes'] as num?)?.toInt() ?? 0,
        dailyTarget: (json['daily_target'] as num?)?.toInt() ?? 4,
        soundFollowsSession: json['sound_follows_session'] as bool? ?? true,
      );
}
