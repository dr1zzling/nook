import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nook/app/providers.dart';
import 'package:nook/core/utils/ids.dart';
import 'package:nook/features/focus/application/timer_controller.dart';
import 'package:nook/features/focus/domain/focus_method.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late ProviderContainer container;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    container = ProviderContainer(
      overrides: [sharedPrefsProvider.overrideWithValue(prefs)],
    );
  });

  tearDown(() => container.dispose());

  test('start memakai preset metode dan menghitung sisa waktu', () {
    container.read(timerProvider.notifier).start(FocusMethod.pomodoro);

    final state = container.read(timerProvider);
    expect(state.active, isTrue);
    expect(state.running, isTrue);
    expect(state.phase, TimerPhase.focus);
    expect(state.plannedBlocks, 4);
    expect(state.remaining.inMinutes, inInclusiveRange(24, 25));
  });

  test('pause menghentikan hitung, resume melanjutkan dari sisa yang sama', () {
    container.read(timerProvider.notifier).start(FocusMethod.custom, focusMinutes: 10, breakMinutes: 2, sessions: 1);
    container.read(timerProvider.notifier).pause();

    final paused = container.read(timerProvider);
    expect(paused.running, isFalse);
    expect(paused.remaining.inSeconds, inInclusiveRange(599, 600));

    container.read(timerProvider.notifier).resume();
    expect(container.read(timerProvider).running, isTrue);
    expect(container.read(timerProvider).remaining.inSeconds, inInclusiveRange(599, 600));
  });

  test('skip fase fokus mencatat sesi dan pindah ke istirahat', () {
    container.read(timerProvider.notifier).start(FocusMethod.custom, focusMinutes: 5, breakMinutes: 3, sessions: 2);
    container.read(timerProvider.notifier).skipPhase();

    final state = container.read(timerProvider);
    expect(state.phase, TimerPhase.shortBreak);
    expect(state.completedBlocks, 1);
    expect(state.remaining.inMinutes, inInclusiveRange(2, 3));
    expect(container.read(sessionsProvider), hasLength(1));
  });

  test('flowtime diakhiri manual membuka ringkasan tanpa jeda', () {
    container.read(timerProvider.notifier).start(FocusMethod.flowtime);
    expect(container.read(timerProvider).countUp, isTrue);

    container.read(timerProvider.notifier).finishFocusNow();

    final state = container.read(timerProvider);
    expect(state.finished, isTrue);
    expect(state.phase, TimerPhase.focus);
    // Di bawah 30 detik tidak layak dicatat sebagai sesi.
    expect(container.read(sessionsProvider), isEmpty);
  });

  test('sesi menyimpan mata pelajaran dan id uuid', () {
    container.read(timerProvider.notifier).start(
          FocusMethod.custom,
          focusMinutes: 5,
          breakMinutes: 2,
          sessions: 2,
          subjectId: 'sub-matematika',
          subjectName: 'Matematika',
        );
    container.read(timerProvider.notifier).skipPhase();

    final session = container.read(sessionsProvider).single;
    expect(session.subjectId, 'sub-matematika');
    expect(session.subjectName, 'Matematika');
    expect(isUuid(session.id), isTrue);
    expect(container.read(timerProvider).lastSessionId, session.id);
  });

  test('stop di tengah blok pendek tidak mencatat sesi', () {
    container.read(timerProvider.notifier).start(FocusMethod.custom, focusMinutes: 5, breakMinutes: 2, sessions: 1);
    container.read(timerProvider.notifier).stop();

    expect(container.read(timerProvider).active, isFalse);
    expect(container.read(sessionsProvider), isEmpty);
  });

  test('state terputus bertahan setelah serialisasi', () {
    final state = TimerState(
      active: false,
      finished: true,
      interrupted: true,
      remaining: Duration.zero,
    ).toJson();

    final restored = TimerState.fromJson(state);
    expect(restored.finished, isTrue);
    expect(restored.interrupted, isTrue);
  });
}
