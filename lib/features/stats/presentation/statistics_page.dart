import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/nook_widgets.dart';
import '../domain/stats.dart';

class StatisticsPage extends ConsumerWidget {
  const StatisticsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final stats = ref.watch(statsProvider);
    final sessions = ref.watch(sessionsProvider);
    final recent = [...sessions.where((s) => s.completed)]
      ..sort((a, b) => b.endedAt.compareTo(a.endedAt));

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
        children: [
          Text('Statistik', style: Theme.of(context).textTheme.displayMedium),
          const SizedBox(height: 6),
          Text(
            'Bukan untuk pamer. Untuk tahu ritme mana yang bekerja.',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: scheme.onSurface.withValues(alpha: 0.6),
                ),
          ),
          const SizedBox(height: 22),
          if (stats.totalSessions == 0)
            StickerCard(
              padding: const EdgeInsets.fromLTRB(18, 22, 18, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Belum ada data', style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 6),
                  Text(
                    'Selesaikan satu sesi fokus, lalu kembali ke sini. Grafik akan terisi sendiri.',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurface.withValues(alpha: 0.55),
                        ),
                  ),
                  const SizedBox(height: 14),
                  NookButton(
                    label: 'Mulai sesi',
                    expand: false,
                    icon: Icons.play_arrow_rounded,
                    onPressed: () => context.go('/focus'),
                  ),
                ],
              ),
            )
          else ...[
            Row(
              children: [
                Expanded(
                  child: _StatCard(
                    label: 'Hari ini',
                    value: '${stats.todayMinutes}',
                    unit: 'menit',
                    caption: '${stats.todaySessions} sesi',
                    accent: NookColors.lime,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _StatCard(
                    label: 'Minggu ini',
                    value: humanDuration(Duration(seconds: stats.weekSeconds)),
                    unit: '',
                    caption: '${stats.weekSessions} sesi',
                    accent: NookColors.periwinkle,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _ChartCard(stats: stats),
            const SizedBox(height: 10),
            _MonthSummary(stats: stats),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _SmallStat(
                    icon: Icons.local_fire_department_outlined,
                    value: '${stats.streakDays}',
                    label: 'hari beruntun',
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _SmallStat(
                    icon: Icons.timer_outlined,
                    value: '${stats.totalSessions}',
                    label: 'total sesi',
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _SmallStat(
                    icon: Icons.stacked_line_chart_rounded,
                    value: humanDuration(Duration(seconds: stats.totalSeconds)),
                    label: 'total fokus',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            const SectionLabel('Per metode'),
            const SizedBox(height: 10),
            StickerCard(
              padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
              child: _Breakdown(data: stats.byMethod, label: Stats.methodLabel),
            ),
            const SizedBox(height: 24),
            const SectionLabel('Per mata pelajaran'),
            const SizedBox(height: 10),
            StickerCard(
              padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
              child: _Breakdown(data: stats.bySubject, label: (key) => key),
            ),
            const SizedBox(height: 24),
            SectionLabel('Riwayat', trailing: Text('${recent.length} sesi')),
            const SizedBox(height: 10),
            for (final s in recent.take(8)) ...[
              _HistoryTile(
                method: Stats.methodLabel(s.method),
                date: shortDate(s.endedAt),
                time: '${s.startedAt.hour.toString().padLeft(2, '0')}.${s.startedAt.minute.toString().padLeft(2, '0')}',
                duration: humanDuration(s.focus),
                task: s.taskTitle,
                subject: s.subjectName,
              ),
              const SizedBox(height: 8),
            ],
          ],
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    required this.unit,
    required this.caption,
    required this.accent,
  });

  final String label;
  final String value;
  final String unit;
  final String caption;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return StickerCard(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(color: accent, shape: BoxShape.circle),
              ),
              const SizedBox(width: 6),
              Text(
                label.toUpperCase(),
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      fontSize: 10,
                      color: scheme.onSurface.withValues(alpha: 0.5),
                    ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Flexible(
                child: Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.displayMedium?.copyWith(fontSize: 30),
                ),
              ),
              if (unit.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(left: 4, bottom: 4),
                  child: Text(
                    unit,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontSize: 12,
                          color: scheme.onSurface.withValues(alpha: 0.5),
                        ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            caption,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontSize: 12,
                  color: scheme.onSurface.withValues(alpha: 0.5),
                ),
          ),
        ],
      ),
    );
  }
}

class _SmallStat extends StatelessWidget {
  const _SmallStat({required this.icon, required this.value, required this.label});

  final IconData icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 12, 10, 10),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: scheme.outline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: scheme.onSurface.withValues(alpha: 0.5)),
          const SizedBox(height: 8),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(value, style: Theme.of(context).textTheme.titleLarge),
          ),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontSize: 10.5,
                  color: scheme.onSurface.withValues(alpha: 0.5),
                ),
          ),
        ],
      ),
    );
  }
}

class _ChartCard extends StatelessWidget {
  const _ChartCard({required this.stats});

  final Stats stats;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final maxSeconds = stats.last7.fold<int>(1, (m, d) => d.seconds > m ? d.seconds : m);

    return StickerCard(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('7 hari terakhir', style: Theme.of(context).textTheme.titleMedium),
              const Spacer(),
              Text(
                'rata-rata ${stats.averageMinutes}m',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontSize: 11.5,
                      color: scheme.onSurface.withValues(alpha: 0.5),
                    ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          SizedBox(
            height: 150,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (var i = 0; i < stats.last7.length; i++) ...[
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text(
                          stats.last7[i].minutes == 0 ? '' : '${stats.last7[i].minutes}',
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                fontSize: 10,
                                color: scheme.onSurface.withValues(alpha: 0.45),
                              ),
                        ),
                        const SizedBox(height: 4),
                        TweenAnimationBuilder<double>(
                          tween: Tween(begin: 0, end: stats.last7[i].seconds / maxSeconds),
                          duration: Duration(milliseconds: 520 + i * 70),
                          curve: Curves.easeOutCubic,
                          builder: (context, v, _) => Container(
                            height: 6 + 92 * v,
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            decoration: BoxDecoration(
                              color: i == stats.last7.length - 1
                                  ? NookColors.lime
                                  : NookColors.periwinkle.withValues(alpha: 0.65),
                              borderRadius: BorderRadius.circular(7),
                              border: i == stats.last7.length - 1
                                  ? Border.all(color: NookColors.ink.withValues(alpha: 0.25))
                                  : null,
                            ),
                          ),
                        ),
                        const SizedBox(height: 7),
                        Text(
                          weekdayShort(stats.last7[i].day),
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                fontSize: 11,
                                color: scheme.onSurface.withValues(alpha: i == stats.last7.length - 1 ? 0.9 : 0.5),
                              ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MonthSummary extends StatelessWidget {
  const _MonthSummary({required this.stats});

  final Stats stats;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: scheme.outline),
      ),
      child: Row(
        children: [
          Icon(Icons.calendar_month_outlined, size: 16, color: scheme.onSurface.withValues(alpha: 0.5)),
          const SizedBox(width: 8),
          Text(
            'Bulan ini',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontSize: 12.5),
          ),
          const Spacer(),
          Text(
            '${humanDuration(Duration(seconds: stats.monthSeconds))} · ${stats.monthSessions} sesi',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontSize: 12,
                  color: scheme.onSurface.withValues(alpha: 0.55),
                ),
          ),
        ],
      ),
    );
  }
}

class _Breakdown extends StatelessWidget {
  const _Breakdown({required this.data, required this.label});

  final Map<String, int> data;
  final String Function(String) label;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    if (data.isEmpty) {
      return Text(
        'Belum ada sesi tercatat.',
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: scheme.onSurface.withValues(alpha: 0.5),
            ),
      );
    }
    final entries = data.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    final total = entries.fold<int>(0, (sum, e) => sum + e.value);

    return Column(
      children: [
        for (var i = 0; i < entries.length; i++) ...[
          Row(
            children: [
              SizedBox(
                width: 102,
                child: Text(
                  label(entries[i].key),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontSize: 12.5),
                ),
              ),
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(99),
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: entries[i].value / total),
                    duration: Duration(milliseconds: 500 + i * 80),
                    curve: Curves.easeOutCubic,
                    builder: (context, v, _) => LinearProgressIndicator(
                      value: v,
                      minHeight: 8,
                      backgroundColor: scheme.outline.withValues(alpha: 0.5),
                      valueColor: AlwaysStoppedAnimation(
                        i == 0 ? NookColors.lime : NookColors.periwinkle,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              SizedBox(
                width: 46,
                child: Text(
                  humanDuration(Duration(seconds: entries[i].value)),
                  textAlign: TextAlign.right,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontSize: 11.5,
                        color: scheme.onSurface.withValues(alpha: 0.55),
                      ),
                ),
              ),
            ],
          ),
          if (i != entries.length - 1) const SizedBox(height: 12),
        ],
      ],
    );
  }
}

class _HistoryTile extends StatelessWidget {
  const _HistoryTile({
    required this.method,
    required this.date,
    required this.time,
    required this.duration,
    this.task,
    this.subject,
  });

  final String method;
  final String date;
  final String time;
  final String duration;
  final String? task;
  final String? subject;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: scheme.outline),
      ),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: const BoxDecoration(color: NookColors.periwinkle, shape: BoxShape.circle),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(method, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontSize: 14)),
                Text(
                  task ?? (subject == null ? '$date · $time' : '$subject · $date'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontSize: 11.5,
                        color: scheme.onSurface.withValues(alpha: 0.5),
                      ),
                ),
              ],
            ),
          ),
          Text(
            duration,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(fontSize: 13.5),
          ),
        ],
      ),
    );
  }
}
