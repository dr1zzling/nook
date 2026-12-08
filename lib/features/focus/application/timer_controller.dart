import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/services/notification_service.dart';
import '../../../core/utils/ids.dart';
import '../../blocker/data/blocker_service.dart';
import '../domain/focus_method.dart';
import '../domain/focus_session.dart';

enum TimerPhase { focus, shortBreak, longBreak }

extension TimerPhaseX on TimerPhase {
  bool get isBreak => this != TimerPhase.focus;
  String get label => switch (this) {
        TimerPhase.focus => 'Fokus',
        TimerPhase.shortBreak => 'Istirahat',
        TimerPhase.longBreak => 'Istirahat panjang',
      };
}

class TimerState {
  const TimerState({
    this.method = FocusMethod.pomodoro,
    this.phase = TimerPhase.focus,
    this.active = false,
    this.running = false,
    this.completedBlocks = 0,
    this.plannedBlocks = 4,
    this.focusMinutes = 25,
    this.breakMinutes = 5,
    this.longBreakMinutes = 15,
    this.sessionsBeforeLongBreak = 4,
    this.phaseTotal = const Duration(minutes: 25),
    this.remaining = const Duration(minutes: 25),
    this.elapsed = Duration.zero,
    this.phaseStartedAt,
    this.endsAt,
    this.runStartedAt,
    this.taskId,
    this.taskTitle,
    this.subjectId,
    this.subjectName,
    this.lastSessionId,
    this.countUp = false,
    this.autoContinue = true,
    this.finished = false,
    this.interrupted = false,
  });

  final FocusMethod method;
  final TimerPhase phase;
  final bool active;
  final bool running;
  final int completedBlocks;
  final int plannedBlocks;
  final int focusMinutes;
  final int breakMinutes;
  final int longBreakMinutes;
  final int sessionsBeforeLongBreak;
  final Duration phaseTotal;
  final Duration remaining;
  final Duration elapsed;
  final DateTime? phaseStartedAt;
  final DateTime? endsAt;
  final DateTime? runStartedAt;
  final String? taskId;
  final String? taskTitle;
  final String? subjectId;
  final String? subjectName;
  final String? lastSessionId;
  final bool countUp;
  final bool autoContinue;
  final bool finished;

  /// Sesi berhenti bukan karena selesai, misalnya izin pembatas dicabut.
  final bool interrupted;

  bool get idle => !active && !finished;

  double get progress {
    if (countUp) return 0;
    if (phaseTotal.inMilliseconds == 0) return 0;
    final p = 1 - remaining.inMilliseconds / phaseTotal.inMilliseconds;
    return p.clamp(0.0, 1.0);
  }

  Duration get displayTime => countUp ? elapsed : remaining;

  TimerState copyWith({
    FocusMethod? method,
    TimerPhase? phase,
    bool? active,
    bool? running,
    int? completedBlocks,
    int? plannedBlocks,
    int? focusMinutes,
    int? breakMinutes,
    int? longBreakMinutes,
    int? sessionsBeforeLongBreak,
    Duration? phaseTotal,
    Duration? remaining,
    Duration? elapsed,
    DateTime? phaseStartedAt,
    DateTime? endsAt,
    DateTime? runStartedAt,
    String? taskId,
    String? taskTitle,
    String? subjectId,
    String? subjectName,
    String? lastSessionId,
    bool? countUp,
    bool? autoContinue,
    bool? finished,
    bool? interrupted,
    bool clearTask = false,
    bool clearEndsAt = false,
  }) =>
      TimerState(
        method: method ?? this.method,
        phase: phase ?? this.phase,
        active: active ?? this.active,
        running: running ?? this.running,
        completedBlocks: completedBlocks ?? this.completedBlocks,
        plannedBlocks: plannedBlocks ?? this.plannedBlocks,
        focusMinutes: focusMinutes ?? this.focusMinutes,
        breakMinutes: breakMinutes ?? this.breakMinutes,
        longBreakMinutes: longBreakMinutes ?? this.longBreakMinutes,
        sessionsBeforeLongBreak: sessionsBeforeLongBreak ?? this.sessionsBeforeLongBreak,
        phaseTotal: phaseTotal ?? this.phaseTotal,
        remaining: remaining ?? this.remaining,
        elapsed: elapsed ?? this.elapsed,
        phaseStartedAt: phaseStartedAt ?? this.phaseStartedAt,
        endsAt: clearEndsAt ? null : (endsAt ?? this.endsAt),
        runStartedAt: runStartedAt ?? this.runStartedAt,
        taskId: clearTask ? null : (taskId ?? this.taskId),
        taskTitle: clearTask ? null : (taskTitle ?? this.taskTitle),
        subjectId: clearTask ? null : (subjectId ?? this.subjectId),
        subjectName: clearTask ? null : (subjectName ?? this.subjectName),
        lastSessionId: lastSessionId ?? this.lastSessionId,
        countUp: countUp ?? this.countUp,
        autoContinue: autoContinue ?? this.autoContinue,
        finished: finished ?? this.finished,
        interrupted: interrupted ?? this.interrupted,
      );

  Map<String, dynamic> toJson() => {
        'method': method.name,
        'phase': phase.name,
        'active': active,
        'running': running,
        'completed': completedBlocks,
        'planned': plannedBlocks,
        'focus_minutes': focusMinutes,
        'break_minutes': breakMinutes,
        'long_minutes': longBreakMinutes,
        'sessions_before_long': sessionsBeforeLongBreak,
        'total_ms': phaseTotal.inMilliseconds,
        'remaining_ms': remaining.inMilliseconds,
        'elapsed_ms': elapsed.inMilliseconds,
        'phase_started': phaseStartedAt?.toIso8601String(),
        'ends_at': endsAt?.toIso8601String(),
        'run_started': runStartedAt?.toIso8601String(),
        'task_id': taskId,
        'task_title': taskTitle,
        'subject_id': subjectId,
        'subject_name': subjectName,
        'last_session_id': lastSessionId,
        'count_up': countUp,
        'auto': autoContinue,
        'finished': finished,
        'interrupted': interrupted,
      };

  factory TimerState.fromJson(Map<String, dynamic> j) => TimerState(
        method: FocusMethodX.fromId(j['method'] as String? ?? 'pomodoro'),
        phase: TimerPhase.values.firstWhere(
          (p) => p.name == j['phase'],
          orElse: () => TimerPhase.focus,
        ),
        active: j['active'] as bool? ?? false,
        running: j['running'] as bool? ?? false,
        completedBlocks: (j['completed'] as num?)?.toInt() ?? 0,
        plannedBlocks: (j['planned'] as num?)?.toInt() ?? 4,
        focusMinutes: (j['focus_minutes'] as num?)?.toInt() ?? 25,
        breakMinutes: (j['break_minutes'] as num?)?.toInt() ?? 5,
        longBreakMinutes: (j['long_minutes'] as num?)?.toInt() ?? 15,
        sessionsBeforeLongBreak: (j['sessions_before_long'] as num?)?.toInt() ?? 4,
        phaseTotal: Duration(milliseconds: (j['total_ms'] as num?)?.toInt() ?? 0),
        remaining: Duration(milliseconds: (j['remaining_ms'] as num?)?.toInt() ?? 0),
        elapsed: Duration(milliseconds: (j['elapsed_ms'] as num?)?.toInt() ?? 0),
        phaseStartedAt: _date(j['phase_started']),
        endsAt: _date(j['ends_at']),
        runStartedAt: _date(j['run_started']),
        taskId: j['task_id'] as String?,
        taskTitle: j['task_title'] as String?,
        subjectId: j['subject_id'] as String?,
        subjectName: j['subject_name'] as String?,
        lastSessionId: j['last_session_id'] as String?,
        countUp: j['count_up'] as bool? ?? false,
        autoContinue: j['auto'] as bool? ?? true,
        finished: j['finished'] as bool? ?? false,
        interrupted: j['interrupted'] as bool? ?? false,
      );

  static DateTime? _date(dynamic v) => v is String ? DateTime.tryParse(v) : null;
}

final timerProvider = NotifierProvider<TimerController, TimerState>(TimerController.new);

class TimerController extends Notifier<TimerState> {
  Timer? _ticker;
  final BlockerService _blocker = const BlockerService();
  DateTime? _lastBlockerCheck;
  bool _checkingBlocker = false;

  @override
  TimerState build() {
    ref.onDispose(() => _ticker?.cancel());
    final restored = _restore();
    if (restored.running) _ensureTicker();
    Future<void>.microtask(() {
      _syncBlocker(restored);
      _scheduleNotification(restored);
    });
    return restored;
  }

  TimerState _restore() {
    final raw = ref.read(localStoreProvider).loadTimer();
    if (raw == null) return const TimerState();
    var s = TimerState.fromJson(raw);
    final now = DateTime.now();
    if (s.running && s.endsAt != null && !s.countUp) {
      var guard = 0;
      while (s.running && s.endsAt != null && !now.isBefore(s.endsAt!) && guard++ < 12) {
        s = _finishPhase(s, s.endsAt!);
      }
      _persist(s);
    }
    return s;
  }

  void start(
    FocusMethod method, {
    int? focusMinutes,
    int? breakMinutes,
    int? sessions,
    String? taskId,
    String? taskTitle,
    String? subjectId,
    String? subjectName,
  }) {
    final settings = ref.read(settingsProvider);
    final preset = presetFor(method, settings);
    final now = DateTime.now();
    final focus = preset.countUp
        ? const Duration(minutes: 0)
        : Duration(minutes: focusMinutes ?? preset.focusMinutes);
    final auto = settings.autoContinue;

    state = TimerState(
      method: method,
      phase: TimerPhase.focus,
      active: true,
      running: true,
      completedBlocks: 0,
      plannedBlocks: preset.countUp ? 1 : (sessions ?? preset.totalFocus),
      focusMinutes: preset.countUp ? 0 : (focusMinutes ?? preset.focusMinutes),
      breakMinutes: breakMinutes ?? preset.breakMinutes,
      longBreakMinutes: preset.longBreakMinutes,
      sessionsBeforeLongBreak: preset.sessionsBeforeLongBreak,
      phaseTotal: focus,
      remaining: focus,
      elapsed: Duration.zero,
      phaseStartedAt: now,
      endsAt: preset.countUp ? null : now.add(focus),
      runStartedAt: now,
      taskId: taskId,
      taskTitle: taskTitle,
      subjectId: subjectId,
      subjectName: subjectName,
      countUp: preset.countUp,
      autoContinue: auto,
    );
    _persist(state);
    _ensureTicker();
    _afterTransition();
  }

  void pause() {
    if (!state.running) return;
    final now = DateTime.now();
    final remaining = state.countUp
        ? state.elapsed
        : (state.endsAt?.difference(now) ?? state.remaining);
    state = state.copyWith(
      running: false,
      remaining: remaining,
      clearEndsAt: true,
      elapsed: state.countUp ? now.difference(state.phaseStartedAt ?? now) : state.elapsed,
    );
    _ticker?.cancel();
    _persist(state);
    NotificationService.instance.cancel();
    _syncBlocker(state);
  }

  void resume() {
    if (!state.active || state.running || state.finished) return;
    final now = DateTime.now();
    state = state.copyWith(
      running: true,
      endsAt: state.countUp ? null : now.add(state.remaining),
      phaseStartedAt: state.countUp ? now.subtract(state.elapsed) : state.phaseStartedAt,
    );
    _persist(state);
    _ensureTicker();
    _afterTransition();
  }

  void stop() {
    final s = state;
    if (s.phase == TimerPhase.focus && s.active) {
      final seconds = s.countUp ? s.elapsed.inSeconds : s.phaseTotal.inSeconds - s.remaining.inSeconds;
      if (seconds >= 60) {
        _recordSession(
          s,
          s.phaseStartedAt ?? DateTime.now().subtract(Duration(seconds: seconds)),
          DateTime.now(),
          seconds,
          completed: false,
        );
      }
    }
    state = const TimerState();
    _ticker?.cancel();
    _persist(state);
    NotificationService.instance.cancel();
    _blocker.setBlocking(false);
  }

  /// Dipakai Flowtime: akhiri fokus kapan pun, lanjut ke istirahat.
  void finishFocusNow() {
    if (!state.countUp || state.phase != TimerPhase.focus) return;
    state = _finishPhase(state, DateTime.now());
    _persist(state);
    _afterTransition();
  }

  void skipPhase() {
    if (!state.active) return;
    state = _finishPhase(state, DateTime.now());
    _persist(state);
    _afterTransition();
  }

  void reset() {
    state = const TimerState();
    _ticker?.cancel();
    _persist(state);
    NotificationService.instance.cancel();
    _blocker.setBlocking(false);
  }

  void setTask(String? id, String? title) {
    state = state.copyWith(taskId: id, taskTitle: title, clearTask: id == null);
    _persist(state);
  }

  void _ensureTicker() {
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(milliseconds: 500), (_) => _tick());
  }

  void _tick() {
    final s = state;
    if (!s.running) return;
    _maybeCheckBlocker(s);
    final now = DateTime.now();

    if (s.countUp) {
      final elapsed = now.difference(s.phaseStartedAt ?? now);
      state = s.copyWith(elapsed: elapsed, remaining: elapsed);
      return;
    }

    final endsAt = s.endsAt;
    if (endsAt == null) return;

    if (now.isBefore(endsAt)) {
      state = s.copyWith(remaining: endsAt.difference(now));
      return;
    }

    var next = s;
    var guard = 0;
    while (next.running && next.endsAt != null && !now.isBefore(next.endsAt!) && guard++ < 12) {
      next = _finishPhase(next, next.endsAt!);
    }
    state = next;
    _persist(next);
    _afterTransition();
  }

  TimerState _finishPhase(TimerState s, DateTime at) {
    var completed = s.completedBlocks;

    if (s.phase == TimerPhase.focus) {
      final seconds = s.countUp
          ? s.elapsed.inSeconds
          : s.phaseTotal.inSeconds.clamp(0, 24 * 3600);
      var lastSessionId = s.lastSessionId;
      if (seconds >= 30) {
        lastSessionId = _recordSession(
          s,
          s.phaseStartedAt ?? at.subtract(Duration(seconds: seconds)),
          at,
          seconds,
          completed: true,
        );
      }
      completed += 1;

      final isLast = completed >= s.plannedBlocks;
      // Flowtime juga berakhir di sini: tombol "Selesai fokus" harus langsung
      // membuka ringkasan, bukan memulai jeda.
      if (isLast) {
        return s.copyWith(
          completedBlocks: completed,
          active: false,
          running: false,
          finished: true,
          remaining: Duration.zero,
          lastSessionId: lastSessionId,
          clearEndsAt: true,
        );
      }

      final longBreak = s.sessionsBeforeLongBreak > 0 &&
          s.longBreakMinutes > 0 &&
          completed % s.sessionsBeforeLongBreak == 0;
      final total = Duration(minutes: longBreak ? s.longBreakMinutes : s.breakMinutes);
      return s.copyWith(
        completedBlocks: completed,
        phase: longBreak ? TimerPhase.longBreak : TimerPhase.shortBreak,
        phaseTotal: total,
        remaining: total,
        elapsed: Duration.zero,
        phaseStartedAt: at,
        endsAt: s.autoContinue ? at.add(total) : null,
        running: s.autoContinue,
        lastSessionId: lastSessionId,
        clearTask: false,
      );
    }

    // Istirahat selesai.
    if (s.method == FocusMethod.flowtime) {
      return s.copyWith(
        active: false,
        running: false,
        finished: true,
        remaining: Duration.zero,
        clearEndsAt: true,
      );
    }
    final total = Duration(minutes: s.focusMinutes);
    return s.copyWith(
      phase: TimerPhase.focus,
      phaseTotal: total,
      remaining: total,
      elapsed: Duration.zero,
      phaseStartedAt: at,
      endsAt: s.autoContinue ? at.add(total) : null,
      running: s.autoContinue,
    );
  }

  String _recordSession(
    TimerState s,
    DateTime startedAt,
    DateTime endedAt,
    int seconds, {
    required bool completed,
    bool interrupted = false,
  }) {
    final session = FocusSession(
      id: newId(),
      method: s.method.name,
      focusSeconds: seconds,
      breakSeconds: 0,
      startedAt: startedAt,
      endedAt: endedAt,
      taskId: s.taskId,
      taskTitle: s.taskTitle,
      subjectId: s.subjectId,
      subjectName: s.subjectName,
      completed: completed,
      interrupted: interrupted,
    );
    ref.read(sessionsProvider.notifier).add(session);
    return session.id;
  }

  void _afterTransition() {
    _syncBlocker(state);
    _scheduleNotification(state);
    if (state.finished) {
      _ticker?.cancel();
      NotificationService.instance.cancel();
      NotificationService.instance.showNow(
        title: 'Sesi selesai',
        body: 'Kamu menyelesaikan ${state.completedBlocks} blok fokus. Kerja bagus.',
      );
    }
  }

  void _syncBlocker(TimerState s) {
    final settings = ref.read(settingsProvider);
    final shouldBlock = s.active && s.running && s.phase == TimerPhase.focus && settings.blockerEnabled;
    _blocker.setBlocking(shouldBlock, until: shouldBlock ? s.endsAt : null);
  }

  /// Cek izin aksesibilitas tiap beberapa detik selama fase fokus. Bila
  /// dicabut di tengah sesi, sesi dihentikan dan ditandai terputus.
  void _maybeCheckBlocker(TimerState s) {
    if (_checkingBlocker || !_blocker.supported) return;
    if (!s.active || s.phase != TimerPhase.focus) return;
    if (!ref.read(settingsProvider).blockerEnabled) return;
    if (ref.read(blockerProvider).blocked.isEmpty) return;

    final now = DateTime.now();
    if (_lastBlockerCheck != null &&
        now.difference(_lastBlockerCheck!) < const Duration(seconds: 5)) {
      return;
    }
    _lastBlockerCheck = now;
    _checkingBlocker = true;
    unawaited(_guardBlocker());
  }

  Future<void> _guardBlocker() async {
    try {
      final status = await _blocker.status();
      if (!status.supported || status.accessibilityEnabled) return;
      final s = state;
      if (!s.active || !s.running || s.phase != TimerPhase.focus) return;
      _stopForPermissionRevoked();
    } finally {
      _checkingBlocker = false;
    }
  }

  void _stopForPermissionRevoked() {
    final s = state;
    if (!s.active) return;
    final seconds = s.countUp
        ? s.elapsed.inSeconds
        : (s.phaseTotal.inSeconds - s.remaining.inSeconds).clamp(0, 24 * 3600);
    var lastSessionId = s.lastSessionId;
    if (seconds >= 30) {
      lastSessionId = _recordSession(
        s,
        s.phaseStartedAt ?? DateTime.now().subtract(Duration(seconds: seconds)),
        DateTime.now(),
        seconds,
        completed: false,
        interrupted: true,
      );
    }

    state = s.copyWith(
      active: false,
      running: false,
      finished: true,
      interrupted: true,
      remaining: Duration.zero,
      lastSessionId: lastSessionId,
      clearEndsAt: true,
    );
    _ticker?.cancel();
    _persist(state);
    NotificationService.instance.cancel();
    _blocker.setBlocking(false);
    NotificationService.instance.showNow(
      title: 'Sesi dihentikan',
      body: 'Izin aksesibilitas dicabut, jadi aplikasi pilihanmu tidak bisa ditahan.',
    );
  }

  void _scheduleNotification(TimerState s) {
    if (!s.running || s.endsAt == null || s.countUp) {
      NotificationService.instance.cancel();
      return;
    }
    final settings = ref.read(settingsProvider);
    if (!settings.notifications) return;
    final focus = s.phase == TimerPhase.focus;
    NotificationService.instance.scheduleAt(
      s.endsAt!,
      title: focus ? 'Fokus selesai' : 'Istirahat selesai',
      body: focus ? 'Waktunya istirahat sejenak.' : 'Siap untuk blok fokus berikutnya?',
    );
  }

  void _persist(TimerState s) {
    ref.read(localStoreProvider).saveTimer(s.active || s.finished ? s.toJson() : null);
  }
}
