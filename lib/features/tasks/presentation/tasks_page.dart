import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/nook_widgets.dart';
import '../domain/study_task.dart';
import 'task_dialogs.dart';

class TasksPage extends ConsumerWidget {
  const TasksPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tasks = ref.watch(tasksProvider);
    final open = tasks.where((t) => !t.done).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    final done = tasks.where((t) => t.done).toList()
      ..sort((a, b) => (b.completedAt ?? b.createdAt).compareTo(a.completedAt ?? a.createdAt));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tugas'),
        leading: IconButton(
          onPressed: () => Navigator.of(context).maybePop(),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        actions: [
          IconButton(
            tooltip: 'Tugas baru',
            onPressed: () => showTaskSheet(context, ref),
            icon: const Icon(Icons.add_rounded),
          ),
        ],
      ),
      body: tasks.isEmpty
          ? EmptyState(
              icon: Icons.checklist_rounded,
              title: 'Daftar tugas masih kosong',
              message: 'Target kecil yang jelas membuat sesi fokus lebih mudah dimulai.',
              action: NookButton(
                label: 'Tambah tugas pertama',
                expand: false,
                onPressed: () => showTaskSheet(context, ref),
              ),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
              children: [
                if (open.isNotEmpty) ...[
                  SectionLabel('Belum selesai · ${open.length}'),
                  const SizedBox(height: 10),
                  for (final task in open) ...[
                    _TaskTile(task: task),
                    const SizedBox(height: 10),
                  ],
                ],
                if (done.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  SectionLabel('Selesai · ${done.length}'),
                  const SizedBox(height: 10),
                  for (final task in done) ...[
                    _TaskTile(task: task),
                    const SizedBox(height: 10),
                  ],
                ],
              ],
            ),
    );
  }
}

class _TaskTile extends ConsumerWidget {
  const _TaskTile({required this.task});

  final StudyTask task;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    return Dismissible(
      key: ValueKey(task.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: NookColors.terracotta,
          borderRadius: BorderRadius.circular(22),
        ),
        child: const Icon(Icons.delete_outline_rounded, color: Colors.white),
      ),
      onDismissed: (_) => ref.read(tasksProvider.notifier).delete(task.id),
      child: StickerCard(
        padding: const EdgeInsets.fromLTRB(14, 14, 8, 14),
        onTap: () => showTaskSheet(context, ref, task: task),
        child: Row(
          children: [
            GestureDetector(
              onTap: () => ref.read(tasksProvider.notifier).toggle(task.id),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 26,
                height: 26,
                decoration: BoxDecoration(
                  color: task.done ? NookColors.lime : Colors.transparent,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: scheme.onSurface.withValues(alpha: 0.3)),
                ),
                child: task.done ? const Icon(Icons.check_rounded, size: 17) : null,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    task.title,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          fontWeight: FontWeight.w500,
                          decoration: task.done ? TextDecoration.lineThrough : null,
                          color: task.done ? scheme.onSurface.withValues(alpha: 0.45) : null,
                        ),
                  ),
                  if (task.note != null && task.note!.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(
                        task.note!,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: scheme.onSurface.withValues(alpha: 0.55),
                              fontSize: 12.5,
                            ),
                      ),
                    ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, size: 18),
          ],
        ),
      ),
    );
  }
}
