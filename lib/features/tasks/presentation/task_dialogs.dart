import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/widgets/nook_widgets.dart';
import '../domain/study_task.dart';

Future<void> showTaskSheet(BuildContext context, WidgetRef ref, {StudyTask? task}) {
  final title = TextEditingController(text: task?.title);
  final note = TextEditingController(text: task?.note);

  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Theme.of(context).colorScheme.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (context) {
      return Padding(
        padding: EdgeInsets.only(
          left: 22,
          right: 22,
          top: 22,
          bottom: MediaQuery.of(context).viewInsets.bottom + 22,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.outline,
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              task == null ? 'Tugas baru' : 'Ubah tugas',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontSize: 22),
            ),
            const SizedBox(height: 18),
            TextField(
              controller: title,
              autofocus: true,
              textCapitalization: TextCapitalization.sentences,
              maxLength: 80,
              decoration: const InputDecoration(
                hintText: 'Contoh: Belajar Python OOP',
                counterText: '',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: note,
              textCapitalization: TextCapitalization.sentences,
              maxLines: 3,
              maxLength: 240,
              decoration: const InputDecoration(
                hintText: 'Catatan kecil (opsional)',
                counterText: '',
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                if (task != null)
                  Expanded(
                    child: NookButton(
                      label: 'Hapus',
                      variant: NookButtonVariant.secondary,
                      icon: Icons.delete_outline_rounded,
                      onPressed: () async {
                        await ref.read(tasksProvider.notifier).delete(task.id);
                        if (context.mounted) Navigator.of(context).pop();
                      },
                    ),
                  ),
                if (task != null) const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: NookButton(
                    label: task == null ? 'Simpan tugas' : 'Simpan perubahan',
                    onPressed: () async {
                      final text = title.text.trim();
                      if (text.isEmpty) return;
                      if (task == null) {
                        await ref.read(tasksProvider.notifier).add(text, note: note.text);
                      } else {
                        await ref.read(tasksProvider.notifier).edit(task.id, text, note: note.text);
                      }
                      if (context.mounted) Navigator.of(context).pop();
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    },
  );
}
