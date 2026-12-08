import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/nook_widgets.dart';
import '../domain/subject.dart';
import 'subject_dialogs.dart';

class SubjectsPage extends ConsumerWidget {
  const SubjectsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final subjects = ref.watch(subjectsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mata pelajaran'),
        leading: IconButton(
          onPressed: () => Navigator.of(context).maybePop(),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        actions: [
          IconButton(
            tooltip: 'Tambah mata pelajaran',
            onPressed: () => showSubjectSheet(context, ref),
            icon: const Icon(Icons.add_rounded),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
          children: [
            Text(
              'Kelompokkan sesi per mata pelajaran supaya statistikmu lebih berguna.',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: scheme.onSurface.withValues(alpha: 0.6),
                  ),
            ),
            const SizedBox(height: 18),
            if (subjects.isEmpty)
              EmptyState(
                icon: Icons.menu_book_rounded,
                title: 'Belum ada mata pelajaran',
                message: 'Tambahkan satu mapel, lalu pilih di layar Fokus sebelum mulai.',
                action: NookButton(
                  label: 'Tambah mapel',
                  expand: false,
                  icon: Icons.add_rounded,
                  onPressed: () => showSubjectSheet(context, ref),
                ),
              )
            else
              for (final subject in subjects) ...[
                _SubjectTile(subject: subject),
                const SizedBox(height: 8),
              ],
          ],
        ),
      ),
    );
  }
}

class _SubjectTile extends ConsumerWidget {
  const _SubjectTile({required this.subject});

  final Subject subject;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final sessions = ref.watch(sessionsProvider)
        .where((s) => s.completed && s.subjectName == subject.name)
        .length;

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: scheme.outline),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: Color(subject.color),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.menu_book_rounded, size: 18, color: NookColors.ink),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(subject.name, style: Theme.of(context).textTheme.titleMedium),
                Text(
                  '$sessions sesi',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontSize: 11.5,
                        color: scheme.onSurface.withValues(alpha: 0.5),
                      ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Hapus',
            onPressed: () => showDeleteSubjectDialog(context, ref, subject),
            icon: Icon(
              Icons.delete_outline_rounded,
              size: 19,
              color: NookColors.terracotta.withValues(alpha: 0.8),
            ),
          ),
        ],
      ),
    );
  }
}
