import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/nook_widgets.dart';
import '../focus/application/timer_controller.dart';
import '../focus/domain/focus_method.dart';
import '../stats/domain/stats.dart';
import '../tasks/domain/study_task.dart';
import '../tasks/presentation/task_dialogs.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final auth = ref.watch(authProvider);
    final stats = ref.watch(statsProvider);
    final tasks = ref.watch(tasksProvider);
    final timer = ref.watch(timerProvider);
    final settings = ref.watch(settingsProvider);
    final now = DateTime.now();

    final today = tasks.where((t) => !t.done).toList();
    final name = auth.user?.name ?? 'Pelajar';

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      greeting(now).toUpperCase(),
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: scheme.onSurface.withValues(alpha: 0.45),
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      name,
                      style: Theme.of(context).textTheme.headlineMedium,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              _Avatar(
                initial: auth.user?.initial ?? 'N',
                onTap: () => context.go('/settings'),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Reveal(child: _HeroCard(stats: stats, target: settings.dailyTarget)),
          if (timer.active) ...[
            const SizedBox(height: 14),
            Reveal(
              delay: const Duration(milliseconds: 60),
              child: _ActiveBanner(
                onTap: () => context.go('/focus'),
              ),
            ),
          ],
          const SizedBox(height: 26),
          SectionLabel(
            'Tugas hari ini',
            trailing: TextButton(
              onPressed: () => context.push('/tasks'),
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                minimumSize: const Size(0, 32),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: const Text('Semua'),
            ),
          ),
          const SizedBox(height: 12),
          StickerCard(
            padding: const EdgeInsets.fromLTRB(6, 6, 6, 6),
            child: today.isEmpty
                ? _EmptyTasks(
                    onAdd: () => showTaskSheet(context, ref),
                  )
                : Column(
                    children: [
                      for (final task in today.take(4)) _TaskRow(task: task),
                      InkWell(
                        onTap: () => showTaskSheet(context, ref),
                        borderRadius: BorderRadius.circular(18),
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
                          child: Row(
                            children: [
                              const Icon(Icons.add_rounded, size: 18),
                              const SizedBox(width: 8),
                              Text('Tambah tugas', style: Theme.of(context).textTheme.labelLarge),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
          ),
          const SizedBox(height: 26),
          const SectionLabel('Mulai cepat'),
          const SizedBox(height: 12),
          SizedBox(
            height: 132,
            child: ListView(
              scrollDirection: Axis.horizontal,
              clipBehavior: Clip.none,
              children: [
                for (final method in const [
                  FocusMethod.pomodoro,
                  FocusMethod.fiftyTwo,
                  FocusMethod.flowtime,
                  FocusMethod.deepWork,
                ])
                  Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: _QuickMethod(method: method),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 26),
          const SectionLabel('Minggu ini'),
          const SizedBox(height: 12),
          _WeekStrip(stats: stats),
        ],
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.initial, required this.onTap});

  final String initial;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return PressScale(
      onTap: onTap,
      child: Container(
        width: 46,
        height: 46,
        decoration: BoxDecoration(
          color: scheme.primaryContainer,
          shape: BoxShape.circle,
          border: Border.all(color: scheme.onSurface.withValues(alpha: 0.15)),
        ),
        alignment: Alignment.center,
        child: Text(
          initial,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 17),
        ),
      ),
    );
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard({required this.stats, required this.target});

  final Stats stats;
  final int target;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: NookColors.navy,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: NookColors.ink.withValues(alpha: 0.25)),
        boxShadow: const [BoxShadow(color: Color(0x1F364C84), offset: Offset(4, 6))],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(27),
        child: Stack(
          children: [
            Positioned(
              right: -26,
              top: -34,
              child: Container(
                width: 124,
                height: 124,
                decoration: BoxDecoration(
                  color: NookColors.periwinkle.withValues(alpha: 0.2),
                  shape: BoxShape.circle,
                ),
              ),
            ),
            Positioned(
              right: -18,
              bottom: -52,
              child: Container(
                width: 104,
                height: 104,
                decoration: BoxDecoration(
                  color: NookColors.lime.withValues(alpha: 0.14),
                  shape: BoxShape.circle,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 22, 22, 18),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          'HARI INI',
                          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                color: NookColors.cream.withValues(alpha: 0.6),
                              ),
                        ),
                        const Spacer(),
                        if (stats.streakDays > 0)
                          Pill('${stats.streakDays} hari beruntun', color: NookColors.lime),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        AnimatedCount(
                          value: stats.todayMinutes,
                          style: Theme.of(context).textTheme.displayLarge?.copyWith(
                                color: NookColors.cream,
                                fontSize: 54,
                              ),
                        ),
                        const SizedBox(width: 8),
                        Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Text(
                            'menit\nfokus',
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  color: NookColors.cream.withValues(alpha: 0.62),
                                  height: 1.15,
                                ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Container(height: 1, color: NookColors.cream.withValues(alpha: 0.14)),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        _HeroStat(label: 'Sesi', value: '${stats.todaySessions}'),
                        _HeroStat(
                          label: 'Minggu ini',
                          value: humanDuration(Duration(seconds: stats.weekSeconds)),
                        ),
                        _HeroStat(label: 'Rata-rata', value: '${stats.averageMinutes}m'),
                      ],
                    ),
                    if (target > 0) ...[
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Text(
                            'Target harian',
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  color: NookColors.cream.withValues(alpha: 0.62),
                                  fontSize: 12,
                                ),
                          ),
                          const Spacer(),
                          Text(
                            '${stats.todaySessions} / $target sesi',
                            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                                  color: stats.todaySessions >= target
                                      ? NookColors.lime
                                      : NookColors.cream.withValues(alpha: 0.75),
                                ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 7),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(99),
                        child: LinearProgressIndicator(
                          value: (stats.todaySessions / target).clamp(0.0, 1.0),
                          minHeight: 6,
                          backgroundColor: NookColors.cream.withValues(alpha: 0.15),
                          valueColor: AlwaysStoppedAnimation(
                            stats.todaySessions >= target ? NookColors.lime : NookColors.periwinkle,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _HeroStat extends StatelessWidget {
  const _HeroStat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(color: NookColors.cream),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: NookColors.cream.withValues(alpha: 0.55),
                  fontSize: 12,
                ),
          ),
        ],
      ),
    );
  }
}

class _ActiveBanner extends ConsumerWidget {
  const _ActiveBanner({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final timer = ref.watch(timerProvider);
    final remaining = timer.countUp ? timer.elapsed : timer.remaining;
    return StickerCard(
      color: NookColors.lime,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      onTap: onTap,
      shadow: false,
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: NookColors.ink,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.timer_rounded, color: NookColors.lime, size: 19),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${timer.phase.label} berjalan',
                  style: Theme.of(context).textTheme.labelLarge,
                ),
                Text(
                  clock(remaining),
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontFeatures: tabularFigures,
                      ),
                ),
              ],
            ),
          ),
          const Icon(Icons.arrow_forward_rounded, size: 18),
        ],
      ),
    );
  }
}

class _EmptyTasks extends StatelessWidget {
  const _EmptyTasks({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 16, 14, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Belum ada target hari ini.', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 4),
          Text(
            'Tulis satu hal kecil yang ingin kamu selesaikan.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurface.withValues(alpha: 0.55),
                ),
          ),
          const SizedBox(height: 10),
          TextButton.icon(
            onPressed: onAdd,
            style: TextButton.styleFrom(padding: EdgeInsets.zero),
            icon: const Icon(Icons.add_rounded, size: 18),
            label: const Text('Tambah tugas'),
          ),
        ],
      ),
    );
  }
}

class _TaskRow extends ConsumerWidget {
  const _TaskRow({required this.task});

  final StudyTask task;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () => ref.read(tasksProvider.notifier).toggle(task.id),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
        child: Row(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                color: task.done ? NookColors.lime : Colors.transparent,
                borderRadius: BorderRadius.circular(7),
                border: Border.all(
                  color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.3),
                ),
              ),
              child: task.done
                  ? const Icon(Icons.check_rounded, size: 15, color: NookColors.ink)
                  : null,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                task.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickMethod extends ConsumerWidget {
  const _QuickMethod({required this.method});

  final FocusMethod method;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final preset = presetFor(method, settings);

    return PressScale(
      onTap: () {
        ref.read(pendingMethodProvider.notifier).set(method);
        context.go('/focus');
      },
      child: Container(
        width: 146,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: Theme.of(context).colorScheme.outline),
          boxShadow: const [BoxShadow(color: Color(0x141B2440), offset: Offset(2, 3))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: _methodAccent(method),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(_methodIcon(method), size: 18, color: NookColors.ink),
            ),
            const Spacer(),
            Text(
              method.label,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 2),
            Text(
              preset.countUp ? 'Bebas' : '${preset.focusMinutes} menit',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.55),
                    fontSize: 12,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

IconData _methodIcon(FocusMethod method) => switch (method) {
      FocusMethod.pomodoro => Icons.timer_outlined,
      FocusMethod.fiftyTwo => Icons.schedule_rounded,
      FocusMethod.flowtime => Icons.waves_rounded,
      FocusMethod.deepWork => Icons.nightlight_round,
      FocusMethod.custom => Icons.tune_rounded,
    };

Color _methodAccent(FocusMethod method) => switch (method) {
      FocusMethod.pomodoro => NookColors.lime,
      FocusMethod.fiftyTwo => NookColors.periwinkle,
      FocusMethod.flowtime => NookColors.cream,
      FocusMethod.deepWork => NookColors.terracotta,
      FocusMethod.custom => NookColors.mist,
    };

class _WeekStrip extends StatelessWidget {
  const _WeekStrip({required this.stats});

  final Stats stats;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final maxSeconds = stats.last7.fold<int>(1, (m, d) => d.seconds > m ? d.seconds : m);

    return StickerCard(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (var i = 0; i < stats.last7.length; i++) ...[
            Expanded(
              child: Column(
                children: [
                  Text(
                    '${stats.last7[i].minutes}',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontSize: 11,
                          color: scheme.onSurface.withValues(alpha: 0.5),
                        ),
                  ),
                  const SizedBox(height: 6),
                  TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: stats.last7[i].seconds / maxSeconds),
                    duration: Duration(milliseconds: 500 + i * 60),
                    curve: Curves.easeOutCubic,
                    builder: (context, v, _) => Container(
                      height: 8 + 66 * v,
                      decoration: BoxDecoration(
                        color: i == stats.last7.length - 1 ? scheme.primary : NookColors.periwinkle,
                        borderRadius: BorderRadius.circular(5),
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    weekdayShort(stats.last7[i].day),
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontSize: 11,
                          color: scheme.onSurface.withValues(alpha: 0.55),
                        ),
                  ),
                ],
              ),
            ),
            if (i != stats.last7.length - 1) const SizedBox(width: 8),
          ],
        ],
      ),
    );
  }
}
