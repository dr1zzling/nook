import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/providers.dart';
import '../../../core/services/notification_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/nook_widgets.dart';
import '../../sounds/application/sound_controller.dart';
import '../../sounds/data/sound_catalog.dart';
import '../../subjects/presentation/subject_dialogs.dart';
import '../../tasks/presentation/task_dialogs.dart';
import '../application/timer_controller.dart';
import '../domain/focus_method.dart';
import 'timer_ring.dart';

class FocusPage extends ConsumerStatefulWidget {
  const FocusPage({super.key});

  @override
  ConsumerState<FocusPage> createState() => _FocusPageState();
}

class _FocusPageState extends ConsumerState<FocusPage> {
  FocusMethod _method = FocusMethod.pomodoro;
  int _focus = 25;
  int _break = 5;
  int _sessions = 4;
  String? _taskId;
  String? _subjectId;

  @override
  void initState() {
    super.initState();
    final settings = ref.read(settingsProvider);
    _focus = settings.defaultFocusMinutes;
    _break = settings.defaultBreakMinutes;
    _sessions = settings.defaultSessions;

    final pending = ref.read(pendingMethodProvider);
    if (pending != null) {
      _method = pending;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref.read(pendingMethodProvider.notifier).set(null);
      });
    }
  }

  Future<void> _start() async {
    final settings = ref.read(settingsProvider);
    if (settings.notifications) {
      await NotificationService.instance.requestPermission();
    }
    final tasks = ref.read(tasksProvider);
    final task = _taskId == null ? null : tasks.where((t) => t.id == _taskId).firstOrNull;
    final subjects = ref.read(subjectsProvider);
    final subject = _subjectId == null ? null : subjects.where((s) => s.id == _subjectId).firstOrNull;

    ref.read(timerProvider.notifier).start(
          _method,
          focusMinutes: _method == FocusMethod.custom ? _focus : null,
          breakMinutes: _method == FocusMethod.custom ? _break : null,
          sessions: _method == FocusMethod.custom ? _sessions : null,
          taskId: task?.id,
          taskTitle: task?.title,
          subjectId: subject?.id,
          subjectName: subject?.name,
        );
  }

  @override
  Widget build(BuildContext context) {
    final timer = ref.watch(timerProvider);

    ref.listen<TimerState>(timerProvider, (prev, next) {
      if (prev == null) return;

      // Audio mengikuti fase fokus. Hanya bereaksi saat status fokus berubah,
      // bukan pada setiap tick timer.
      final wasFocusActive = prev.active && prev.running && prev.phase == TimerPhase.focus;
      final isFocusActive = next.active && next.running && next.phase == TimerPhase.focus;
      if (wasFocusActive != isFocusActive) {
        ref.read(soundProvider.notifier).syncWithSession(isFocusActive);
      }

      if (prev.phase != next.phase && next.active) {
        HapticFeedback.mediumImpact();
        final text = next.phase == TimerPhase.focus
            ? 'Waktunya fokus lagi.'
            : (next.phase == TimerPhase.longBreak ? 'Istirahat panjang. Santai dulu.' : 'Istirahat sejenak.');
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(text), duration: const Duration(seconds: 3)));
      }
      if (!prev.finished && next.finished) {
        HapticFeedback.heavyImpact();
      }
    });

    return SafeArea(
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 420),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        child: timer.finished
            ? _FinishedView(key: const ValueKey('finished'), timer: timer)
            : timer.active
                ? _RunningView(key: const ValueKey('running'), timer: timer)
                : _SetupView(
                    key: const ValueKey('setup'),
                    method: _method,
                    focus: _focus,
                    rest: _break,
                    sessions: _sessions,
                    taskId: _taskId,
                    subjectId: _subjectId,
                    onMethod: (m) => setState(() => _method = m),
                    onFocus: (v) => setState(() => _focus = v),
                    onBreak: (v) => setState(() => _break = v),
                    onSessions: (v) => setState(() => _sessions = v),
                    onTask: (id) => setState(() => _taskId = id),
                    onSubject: (id) => setState(() => _subjectId = id),
                    onStart: _start,
                  ),
      ),
    );
  }
}

// ------------------------------------------------------------------ setup

class _SetupView extends ConsumerWidget {
  const _SetupView({
    super.key,
    required this.method,
    required this.focus,
    required this.rest,
    required this.sessions,
    required this.taskId,
    required this.subjectId,
    required this.onMethod,
    required this.onFocus,
    required this.onBreak,
    required this.onSessions,
    required this.onTask,
    required this.onSubject,
    required this.onStart,
  });

  final FocusMethod method;
  final int focus;
  final int rest;
  final int sessions;
  final String? taskId;
  final String? subjectId;
  final ValueChanged<FocusMethod> onMethod;
  final ValueChanged<int> onFocus;
  final ValueChanged<int> onBreak;
  final ValueChanged<int> onSessions;
  final ValueChanged<String?> onTask;
  final ValueChanged<String?> onSubject;
  final Future<void> Function() onStart;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final settings = ref.watch(settingsProvider);
    final tasks = ref.watch(tasksProvider).where((t) => !t.done).toList();
    final blocker = ref.watch(blockerProvider);
    final sound = ref.watch(soundProvider);
    final subjects = ref.watch(subjectsProvider);
    final preset = presetFor(method, settings);
    final track = trackById(sound.trackId);

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
      children: [
        Text('Fokus', style: Theme.of(context).textTheme.displayMedium),
        const SizedBox(height: 6),
        Text(
          'Pilih ritme. Nook yang jaga waktu dan gangguannya.',
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: scheme.onSurface.withValues(alpha: 0.6),
              ),
        ),
        const SizedBox(height: 22),
        SectionLabel('Metode'),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final m in FocusMethod.values)
              _MethodChip(
                method: m,
                selected: m == method,
                onTap: () => onMethod(m),
              ),
          ],
        ),
        const SizedBox(height: 20),
        StickerCard(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    preset.countUp ? 'Bebas' : '$focus',
                    style: Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: 44),
                  ),
                  if (!preset.countUp) ...[
                    const SizedBox(width: 6),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 7),
                      child: Text(
                        'menit fokus',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: scheme.onSurface.withValues(alpha: 0.55),
                            ),
                      ),
                    ),
                  ],
                  const Spacer(),
                  Pill(
                    preset.countUp ? 'Hitung naik' : '${preset.totalFocus} blok',
                    color: NookColors.periwinkle.withValues(alpha: 0.4),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                method.tagline,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurface.withValues(alpha: 0.6),
                    ),
              ),
              const SizedBox(height: 18),
              if (method == FocusMethod.custom) ...[
                _Stepper(
                  label: 'Durasi fokus',
                  value: focus,
                  suffix: 'm',
                  min: 5,
                  max: 180,
                  step: 5,
                  onChanged: onFocus,
                ),
                const SizedBox(height: 12),
                _Stepper(
                  label: 'Istirahat',
                  value: rest,
                  suffix: 'm',
                  min: 1,
                  max: 60,
                  onChanged: onBreak,
                ),
                const SizedBox(height: 12),
                _Stepper(
                  label: 'Jumlah blok',
                  value: sessions,
                  suffix: 'x',
                  min: 1,
                  max: 12,
                  onChanged: onSessions,
                ),
              ] else ...[
                Row(
                  children: [
                    _MiniStat(label: 'Fokus', value: preset.countUp ? 'Bebas' : '${preset.focusMinutes}m'),
                    _MiniStat(label: 'Istirahat', value: '${preset.breakMinutes}m'),
                    if (preset.longBreakMinutes > 0)
                      _MiniStat(label: 'Panjang', value: '${preset.longBreakMinutes}m'),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Icon(Icons.tune_rounded, size: 14, color: scheme.onSurface.withValues(alpha: 0.4)),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'Atur durasi bawaan di Setelan.',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              fontSize: 12,
                              color: scheme.onSurface.withValues(alpha: 0.45),
                            ),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 22),
        SectionLabel(
          'Mata pelajaran',
          trailing: TextButton(
            onPressed: () async {
              final subject = await showSubjectSheet(context, ref);
              if (subject != null) onSubject(subject.id);
            },
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              minimumSize: const Size(0, 32),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: const Text('Baru'),
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 40,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: SubjectChip(
                  label: 'Tanpa mapel',
                  color: 0xFFEDF1FB,
                  selected: subjectId == null,
                  onTap: () => onSubject(null),
                ),
              ),
              for (final subject in subjects)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: SubjectChip(
                    label: subject.name,
                    color: subject.color,
                    selected: subjectId == subject.id,
                    onTap: () => onSubject(subject.id),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        SectionLabel(
          'Tugas sesi ini',
          trailing: TextButton(
            onPressed: () => showTaskSheet(context, ref),
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              minimumSize: const Size(0, 32),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: const Text('Baru'),
          ),
        ),
        const SizedBox(height: 10),
        if (tasks.isEmpty)
          StickerCard(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
            shadow: false,
            child: Text(
              'Belum ada tugas. Kamu bisa mulai tanpa target, tapi satu target kecil membantu.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurface.withValues(alpha: 0.55),
                  ),
            ),
          )
        else
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                _TaskChip(
                  label: 'Tanpa tugas',
                  selected: taskId == null,
                  onTap: () => onTask(null),
                ),
                for (final t in tasks)
                  _TaskChip(
                    label: t.title,
                    selected: taskId == t.id,
                    onTap: () => onTask(t.id),
                  ),
              ],
            ),
          ),
        const SizedBox(height: 22),
        SectionLabel('Pendamping'),
        const SizedBox(height: 10),
        StickerCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              _InfoRow(
                icon: Icons.shield_outlined,
                title: 'Aplikasi dibatasi',
                value: blocker.blocked.isEmpty
                    ? 'Belum ada'
                    : '${blocker.blocked.length} aplikasi',
                onTap: () => context.push('/blocker'),
              ),
              Divider(height: 1, color: scheme.outline),
              _InfoRow(
                icon: Icons.graphic_eq_rounded,
                title: 'Suara',
                value: track?.name ?? 'Mati',
                onTap: () => context.go('/sounds'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 26),
        NookButton(
          label: 'Mulai fokus',
          icon: Icons.play_arrow_rounded,
          height: 58,
          onPressed: () => onStart(),
        ),
        const SizedBox(height: 10),
        Center(
          child: Text(
            settings.autoContinue
                ? 'Istirahat dan blok berikutnya berjalan otomatis.'
                : 'Timer berhenti di setiap pergantian fase.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontSize: 12,
                  color: scheme.onSurface.withValues(alpha: 0.45),
                ),
          ),
        ),
      ],
    );
  }
}

class _MethodChip extends StatelessWidget {
  const _MethodChip({required this.method, required this.selected, required this.onTap});

  final FocusMethod method;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return PressScale(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
        decoration: BoxDecoration(
          color: selected ? scheme.primary : scheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: selected ? scheme.primary : scheme.outline),
        ),
        child: Text(
          method.label,
          style: TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w500,
            color: selected ? scheme.onPrimary : scheme.onSurface.withValues(alpha: 0.75),
          ),
        ),
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(value, style: Theme.of(context).textTheme.titleLarge),
          Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontSize: 11.5,
                  color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5),
                ),
          ),
        ],
      ),
    );
  }
}

class _Stepper extends StatelessWidget {
  const _Stepper({
    required this.label,
    required this.value,
    required this.suffix,
    required this.min,
    required this.max,
    required this.onChanged,
    this.step = 1,
  });

  final String label;
  final int value;
  final String suffix;
  final int min;
  final int max;
  final int step;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      children: [
        Expanded(child: Text(label, style: Theme.of(context).textTheme.bodyLarge)),
        _RoundIcon(
          icon: Icons.remove_rounded,
          enabled: value > min,
          onTap: () => onChanged((value - step).clamp(min, max)),
        ),
        SizedBox(
          width: 62,
          child: Text(
            '$value$suffix',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(fontFeatures: tabularFigures),
          ),
        ),
        _RoundIcon(
          icon: Icons.add_rounded,
          enabled: value < max,
          onTap: () => onChanged((value + step).clamp(min, max)),
        ),
        const SizedBox(width: 4),
        Icon(Icons.circle, size: 4, color: scheme.outline),
      ],
    );
  }
}

class _RoundIcon extends StatelessWidget {
  const _RoundIcon({required this.icon, required this.enabled, required this.onTap});

  final IconData icon;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Opacity(
      opacity: enabled ? 1 : 0.35,
      child: PressScale(
        onTap: enabled ? onTap : null,
        child: Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: scheme.outline),
            color: scheme.surface,
          ),
          child: Icon(icon, size: 16),
        ),
      ),
    );
  }
}

class _TaskChip extends StatelessWidget {
  const _TaskChip({required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: PressScale(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
          decoration: BoxDecoration(
            color: selected ? NookColors.lime : scheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: selected ? NookColors.ink.withValues(alpha: 0.3) : scheme.outline),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (selected) ...[
                const Icon(Icons.check_rounded, size: 14),
                const SizedBox(width: 5),
              ],
              Text(
                label,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w500,
                  color: scheme.onSurface.withValues(alpha: 0.8),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.title, required this.value, required this.onTap});

  final IconData icon;
  final String title;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(22),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
        child: Row(
          children: [
            Icon(icon, size: 20, color: scheme.onSurface.withValues(alpha: 0.7)),
            const SizedBox(width: 12),
            Expanded(child: Text(title, style: Theme.of(context).textTheme.bodyLarge)),
            Text(
              value,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurface.withValues(alpha: 0.5),
                  ),
            ),
            const SizedBox(width: 4),
            Icon(Icons.chevron_right_rounded, size: 18, color: scheme.onSurface.withValues(alpha: 0.35)),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------- running

class _RunningView extends ConsumerWidget {
  const _RunningView({super.key, required this.timer});

  final TimerState timer;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final blocker = ref.watch(blockerProvider);
    final sound = ref.watch(soundProvider);
    final track = trackById(sound.trackId);
    final isFocus = timer.phase == TimerPhase.focus;
    final remaining = timer.countUp ? timer.elapsed : timer.remaining;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
      children: [
        Row(
          children: [
            Pill(
              timer.method.label,
              color: isFocus ? NookColors.lime : NookColors.periwinkle,
            ),
            const SizedBox(width: 8),
            Pill(
              'Blok ${timer.completedBlocks + (isFocus ? 1 : 0)} / ${timer.plannedBlocks}',
              color: scheme.surfaceContainerHighest,
              textColor: scheme.onSurface.withValues(alpha: 0.7),
            ),
            const Spacer(),
            if (!timer.running)
              const Pill('Jeda', color: NookColors.terracotta, textColor: Colors.white),
          ],
        ),
        const SizedBox(height: 12),
        Center(
          child: TimerRing(
            progress: timer.progress,
            time: clock(remaining),
            phase: timer.phase.label,
            running: timer.running,
            countUp: timer.countUp,
            caption: timer.countUp ? 'Berjalan bebas' : null,
          ),
        ),
        const SizedBox(height: 6),
        Center(
          child: _SessionDots(
            total: timer.plannedBlocks,
            done: timer.completedBlocks,
          ),
        ),
        if (timer.subjectName != null) ...[
          const SizedBox(height: 16),
          Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
              decoration: BoxDecoration(
                color: NookColors.mist,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: scheme.outline),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.menu_book_rounded, size: 15, color: NookColors.ink),
                  const SizedBox(width: 7),
                  Text(
                    timer.subjectName!,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: NookColors.ink),
                  ),
                ],
              ),
            ),
          ),
        ],
        if (timer.taskTitle != null) ...[
          const SizedBox(height: 16),
          Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
              decoration: BoxDecoration(
                color: scheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: scheme.outline),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.checklist_rounded, size: 15, color: scheme.onSurface.withValues(alpha: 0.6)),
                  const SizedBox(width: 7),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 230),
                    child: Text(
                      timer.taskTitle!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
        const SizedBox(height: 26),
        if (timer.countUp && isFocus)
          NookButton(
            label: 'Selesai fokus',
            icon: Icons.check_rounded,
            height: 58,
            onPressed: () => ref.read(timerProvider.notifier).finishFocusNow(),
          )
        else
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _CircleButton(
                icon: Icons.stop_rounded,
                label: 'Akhiri',
                size: 58,
                onTap: () => _confirmStop(context, ref),
              ),
              const SizedBox(width: 22),
              _CircleButton(
                icon: timer.running ? Icons.pause_rounded : Icons.play_arrow_rounded,
                label: timer.running ? 'Jeda' : 'Lanjut',
                size: 82,
                filled: true,
                onTap: () {
                  final controller = ref.read(timerProvider.notifier);
                  timer.running ? controller.pause() : controller.resume();
                },
              ),
              const SizedBox(width: 22),
              _CircleButton(
                icon: Icons.skip_next_rounded,
                label: isFocus ? 'Istirahat' : 'Fokus',
                size: 58,
                onTap: () => ref.read(timerProvider.notifier).skipPhase(),
              ),
            ],
          ),
        const SizedBox(height: 26),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (isFocus && timer.running && blocker.blocked.isNotEmpty) ...[
              Icon(Icons.lock_outline_rounded, size: 14, color: scheme.onSurface.withValues(alpha: 0.5)),
              const SizedBox(width: 5),
              Text(
                '${blocker.blocked.length} aplikasi ditahan',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontSize: 12,
                      color: scheme.onSurface.withValues(alpha: 0.5),
                    ),
              ),
            ],
            if (track != null) ...[
              if (isFocus && timer.running && blocker.blocked.isNotEmpty) const SizedBox(width: 14),
              Icon(Icons.graphic_eq_rounded, size: 14, color: scheme.onSurface.withValues(alpha: 0.5)),
              const SizedBox(width: 5),
              Text(
                track.name,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontSize: 12,
                      color: scheme.onSurface.withValues(alpha: 0.5),
                    ),
              ),
            ],
          ],
        ),
      ],
    );
  }

  Future<void> _confirmStop(BuildContext context, WidgetRef ref) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Akhiri sesi?'),
        content: const Text('Blok fokus yang belum selesai tidak akan dihitung penuh.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Batal')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Akhiri')),
        ],
      ),
    );
    if (ok == true) ref.read(timerProvider.notifier).stop();
  }
}

class _SessionDots extends StatelessWidget {
  const _SessionDots({required this.total, required this.done});

  final int total;
  final int done;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < total.clamp(1, 12); i++)
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            margin: const EdgeInsets.symmetric(horizontal: 3),
            width: i == done ? 20 : 8,
            height: 8,
            decoration: BoxDecoration(
              color: i < done
                  ? NookColors.lime
                  : (i == done ? scheme.primary : scheme.outline),
              borderRadius: BorderRadius.circular(99),
            ),
          ),
      ],
    );
  }
}

class _CircleButton extends StatelessWidget {
  const _CircleButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.size = 58,
    this.filled = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final double size;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      children: [
        PressScale(
          onTap: onTap,
          child: Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              color: filled ? scheme.primary : scheme.surfaceContainerHighest,
              shape: BoxShape.circle,
              border: Border.all(color: filled ? scheme.primary : scheme.outline),
            ),
            child: Icon(
              icon,
              size: filled ? 34 : 24,
              color: filled ? scheme.onPrimary : scheme.onSurface.withValues(alpha: 0.8),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          label,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontSize: 11.5,
                color: scheme.onSurface.withValues(alpha: 0.55),
              ),
        ),
      ],
    );
  }
}

// --------------------------------------------------------------- finished

class _FinishedView extends ConsumerStatefulWidget {
  const _FinishedView({super.key, required this.timer});

  final TimerState timer;

  @override
  ConsumerState<_FinishedView> createState() => _FinishedViewState();
}

class _FinishedViewState extends ConsumerState<_FinishedView> {
  final _recall = List.generate(3, (_) => TextEditingController());
  bool _busy = false;

  TimerState get timer => widget.timer;

  @override
  void dispose() {
    for (final controller in _recall) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _saveRecall() async {
    final items = _recall
        .map((c) => c.text.trim())
        .where((t) => t.isNotEmpty)
        .toList();
    if (items.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tulis minimal satu hal yang kamu ingat.')),
      );
      return;
    }
    setState(() => _busy = true);
    await ref.read(recallProvider.notifier).add(
          content: items.join('\n'),
          sessionId: timer.lastSessionId,
          subjectName: timer.subjectName,
        );
    if (!mounted) return;
    FocusScope.of(context).unfocus();
    setState(() => _busy = false);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Catatan recall tersimpan.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final interrupted = timer.interrupted;
    final recorded = timer.lastSessionId == null
        ? null
        : ref
            .watch(sessionsProvider)
            .where((s) => s.id == timer.lastSessionId)
            .firstOrNull;
    final minutes = interrupted && recorded != null
        ? (recorded.focusSeconds / 60).round()
        : (timer.countUp
            ? (timer.elapsed.inSeconds / 60).round()
            : timer.completedBlocks * timer.focusMinutes);
    final notes = ref
        .watch(recallProvider)
        .where((n) => timer.lastSessionId != null && n.sessionId == timer.lastSessionId)
        .toList();
    final savedItems = notes.isEmpty ? const <String>[] : notes.last.items;

    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 28),
      children: [
        const SizedBox(height: 12),
        Center(
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0.7, end: 1),
            duration: const Duration(milliseconds: 520),
            curve: Curves.elasticOut,
            builder: (context, v, child) => Transform.scale(scale: v, child: child),
            child: Container(
              width: 118,
              height: 118,
              decoration: BoxDecoration(
                color: interrupted ? NookColors.terracotta.withValues(alpha: 0.2) : NookColors.lime,
                shape: BoxShape.circle,
                border: Border.all(color: NookColors.ink.withValues(alpha: 0.25), width: 1.4),
                boxShadow: const [BoxShadow(color: Color(0x221B2440), offset: Offset(4, 5))],
              ),
              child: Icon(
                interrupted ? Icons.lock_open_rounded : Icons.check_rounded,
                size: 52,
                color: interrupted ? NookColors.terracotta : NookColors.ink,
              ),
            ),
          ),
        ),
        const SizedBox(height: 28),
        Text(
          interrupted ? 'Sesi terhenti.' : 'Sesi selesai.',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.displayMedium,
        ),
        const SizedBox(height: 8),
        Text(
          interrupted
              ? 'Izin aksesibilitas dicabut, jadi pembatas aplikasi berhenti. Aktifkan lagi di Setelan, lalu mulai sesi baru.'
              : 'Tidak perlu langsung lanjut. Beri jeda sebentar sebelum sesi berikutnya.',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: scheme.onSurface.withValues(alpha: 0.6),
              ),
        ),
        const SizedBox(height: 28),
        StickerCard(
          child: Column(
            children: [
              Row(
                children: [
                  _SummaryStat(value: '$minutes', label: 'menit fokus'),
                  _SummaryStat(value: '${timer.completedBlocks}', label: 'blok selesai'),
                  _SummaryStat(value: timer.method.label, label: 'metode', small: true),
                ],
              ),
              if (timer.subjectName != null || timer.taskTitle != null) ...[
                const SizedBox(height: 18),
                Container(height: 1, color: scheme.outline),
                const SizedBox(height: 14),
                if (timer.subjectName != null)
                  _SummaryLine(
                    icon: Icons.menu_book_rounded,
                    text: timer.subjectName!,
                  ),
                if (timer.taskTitle != null) ...[
                  if (timer.subjectName != null) const SizedBox(height: 8),
                  _SummaryLine(
                    icon: Icons.checklist_rounded,
                    text: timer.taskTitle!,
                  ),
                ],
              ],
            ],
          ),
        ),
        const SizedBox(height: 18),
        StickerCard(
          color: NookColors.mist,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: NookColors.navy,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.psychology_alt_outlined, size: 18, color: NookColors.cream),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Active recall',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(color: NookColors.ink),
                        ),
                        Text(
                          'Tutup catatan. Tulis 3 hal yang masih kamu ingat.',
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                fontSize: 12,
                                color: NookColors.ink.withValues(alpha: 0.6),
                              ),
                        ),
                      ],
                    ),
                  ),
                  if (savedItems.isNotEmpty)
                    const Pill('Tersimpan', color: NookColors.lime, textColor: NookColors.ink),
                ],
              ),
              const SizedBox(height: 14),
              if (savedItems.isNotEmpty)
                for (var i = 0; i < savedItems.length; i++) ...[
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.check_circle_rounded, size: 16, color: NookColors.navy),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          savedItems[i],
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: NookColors.ink),
                        ),
                      ),
                    ],
                  ),
                  if (i != savedItems.length - 1) const SizedBox(height: 8),
                ]
              else ...[
                for (var i = 0; i < _recall.length; i++) ...[
                  TextField(
                    controller: _recall[i],
                    textCapitalization: TextCapitalization.sentences,
                    maxLength: 140,
                    minLines: 1,
                    maxLines: 2,
                    style: const TextStyle(color: NookColors.ink),
                    decoration: InputDecoration(
                      hintText: 'Hal yang diingat #${i + 1}',
                      counterText: '',
                      fillColor: NookColors.cream,
                    ),
                  ),
                  if (i != _recall.length - 1) const SizedBox(height: 8),
                ],
                const SizedBox(height: 12),
                NookButton(
                  label: 'Simpan recall',
                  icon: Icons.save_outlined,
                  loading: _busy,
                  onPressed: _saveRecall,
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 26),
        NookButton(
          label: 'Kembali ke beranda',
          onPressed: () {
            ref.read(timerProvider.notifier).reset();
            context.go('/home');
          },
        ),
        const SizedBox(height: 10),
        NookButton(
          label: 'Fokus lagi',
          variant: NookButtonVariant.secondary,
          onPressed: () => ref.read(timerProvider.notifier).reset(),
        ),
      ],
    );
  }
}

class _SummaryLine extends StatelessWidget {
  const _SummaryLine({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 16, color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5)),
        const SizedBox(width: 8),
        Expanded(child: Text(text, style: Theme.of(context).textTheme.bodyMedium)),
      ],
    );
  }
}

class _SummaryStat extends StatelessWidget {
  const _SummaryStat({required this.value, required this.label, this.small = false});

  final String value;
  final String label;
  final bool small;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontSize: small ? 17 : 26),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontSize: 11.5,
                  color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5),
                ),
          ),
        ],
      ),
    );
  }
}
