import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/providers.dart';
import '../../../core/env.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/nook_widgets.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final auth = ref.watch(authProvider);
    final settings = ref.watch(settingsProvider);
    final blocker = ref.watch(blockerProvider);
    final user = auth.user;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        children: [
          Text('Setelan', style: Theme.of(context).textTheme.displayMedium),
          const SizedBox(height: 6),
          Text(
            'Sesuaikan Nook dengan cara kamu belajar.',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: scheme.onSurface.withValues(alpha: 0.6),
                ),
          ),
          const SizedBox(height: 22),
          StickerCard(
            padding: const EdgeInsets.fromLTRB(16, 16, 12, 16),
            child: Row(
              children: [
                Container(
                  width: 54,
                  height: 54,
                  decoration: BoxDecoration(
                    color: NookColors.lime,
                    shape: BoxShape.circle,
                    border: Border.all(color: NookColors.ink.withValues(alpha: 0.2)),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    user?.initial ?? 'N',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontSize: 22),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user?.name ?? 'Pelajar',
                        style: Theme.of(context).textTheme.titleLarge,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        user?.email ?? '-',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              fontSize: 12.5,
                              color: scheme.onSurface.withValues(alpha: 0.5),
                            ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (auth.localMode) ...[
                        const SizedBox(height: 6),
                        const Pill('Mode lokal', color: NookColors.periwinkle),
                      ],
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Ubah nama',
                  onPressed: () => _editName(context, ref, user?.name ?? ''),
                  icon: const Icon(Icons.edit_outlined, size: 19),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const SectionLabel('Sesi'),
          const SizedBox(height: 10),
          StickerCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                _NumberTile(
                  title: 'Durasi fokus bawaan',
                  value: '${settings.defaultFocusMinutes} menit',
                  onTap: () => _pickNumber(
                    context,
                    ref,
                    title: 'Durasi fokus bawaan',
                    value: settings.defaultFocusMinutes,
                    min: 5,
                    max: 180,
                    step: 5,
                    onSave: (v) => ref.read(settingsProvider.notifier).update(defaultFocusMinutes: v),
                  ),
                ),
                _line(scheme),
                _NumberTile(
                  title: 'Istirahat bawaan',
                  value: '${settings.defaultBreakMinutes} menit',
                  onTap: () => _pickNumber(
                    context,
                    ref,
                    title: 'Istirahat bawaan',
                    value: settings.defaultBreakMinutes,
                    min: 1,
                    max: 60,
                    step: 1,
                    onSave: (v) => ref.read(settingsProvider.notifier).update(defaultBreakMinutes: v),
                  ),
                ),
                _line(scheme),
                _NumberTile(
                  title: 'Istirahat panjang',
                  value: '${settings.defaultLongBreakMinutes} menit',
                  onTap: () => _pickNumber(
                    context,
                    ref,
                    title: 'Istirahat panjang',
                    value: settings.defaultLongBreakMinutes,
                    min: 0,
                    max: 45,
                    step: 5,
                    onSave: (v) => ref.read(settingsProvider.notifier).update(defaultLongBreakMinutes: v),
                  ),
                ),
                _line(scheme),
                _NumberTile(
                  title: 'Blok per siklus',
                  value: '${settings.sessionsBeforeLongBreak} blok',
                  onTap: () => _pickNumber(
                    context,
                    ref,
                    title: 'Blok sebelum istirahat panjang',
                    value: settings.sessionsBeforeLongBreak,
                    min: 2,
                    max: 8,
                    step: 1,
                    onSave: (v) => ref.read(settingsProvider.notifier).update(sessionsBeforeLongBreak: v),
                  ),
                ),
                _line(scheme),
                _SwitchTile(
                  title: 'Lanjut otomatis',
                  subtitle: 'Timer pindah fase tanpa menunggu tombol.',
                  value: settings.autoContinue,
                  onChanged: (v) => ref.read(settingsProvider.notifier).update(autoContinue: v),
                ),
                _line(scheme),
                _NumberTile(
                  title: 'Target pomodoro harian',
                  value: '${settings.dailyTarget} sesi',
                  onTap: () => _pickNumber(
                    context,
                    ref,
                    title: 'Target pomodoro harian',
                    value: settings.dailyTarget,
                    min: 1,
                    max: 16,
                    step: 1,
                    onSave: (v) => ref.read(settingsProvider.notifier).update(dailyTarget: v),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const SectionLabel('Mata pelajaran'),
          const SizedBox(height: 10),
          StickerCard(
            padding: EdgeInsets.zero,
            child: _NavTile(
              title: 'Kelola mata pelajaran',
              value: '${ref.watch(subjectsProvider).length} mapel',
              icon: Icons.menu_book_outlined,
              onTap: () => context.push('/subjects'),
            ),
          ),
          const SizedBox(height: 24),
          const SectionLabel('Suara & notifikasi'),
          const SizedBox(height: 10),
          StickerCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                _SwitchTile(
                  title: 'Notifikasi sesi',
                  subtitle: 'Beri tahu saat fokus atau istirahat selesai.',
                  value: settings.notifications,
                  onChanged: (v) => ref.read(settingsProvider.notifier).update(notifications: v),
                ),
                _line(scheme),
                _SwitchTile(
                  title: 'Suara mengikuti sesi',
                  subtitle: 'Audio berhenti saat istirahat dan berbunyi lagi saat fokus.',
                  value: settings.soundFollowsSession,
                  onChanged: (v) => ref.read(settingsProvider.notifier).update(soundFollowsSession: v),
                ),
                _line(scheme),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text('Volume suara bawaan', style: Theme.of(context).textTheme.bodyLarge),
                          ),
                          Text(
                            '${(settings.soundVolume * 100).round()}%',
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  color: scheme.onSurface.withValues(alpha: 0.5),
                                ),
                          ),
                        ],
                      ),
                      Slider(
                        value: settings.soundVolume,
                        onChanged: (v) => ref.read(settingsProvider.notifier).update(soundVolume: v),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const SectionLabel('Pembatas aplikasi'),
          const SizedBox(height: 10),
          StickerCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                _NavTile(
                  title: 'Kelola aplikasi',
                  value: !blocker.status.supported
                      ? 'Hanya Android'
                      : blocker.status.accessibilityEnabled
                          ? '${blocker.blocked.length} dibatasi'
                          : 'Izin belum aktif',
                  icon: Icons.shield_outlined,
                  onTap: () => context.push('/blocker'),
                ),
                _line(scheme),
                _SwitchTile(
                  title: 'Aktifkan saat fokus',
                  subtitle: 'Blokir hanya berjalan di fase fokus.',
                  value: settings.blockerEnabled,
                  onChanged: (v) => ref.read(settingsProvider.notifier).update(blockerEnabled: v),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const SectionLabel('Tampilan'),
          const SizedBox(height: 10),
          StickerCard(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Tema', style: Theme.of(context).textTheme.bodyLarge),
                const SizedBox(height: 10),
                Row(
                  children: [
                    for (final option in const [('system', 'Sistem'), ('light', 'Terang'), ('dark', 'Gelap')])
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: _ThemeChip(
                          label: option.$2,
                          selected: settings.themeMode == option.$1,
                          onTap: () => ref.read(settingsProvider.notifier).update(themeMode: option.$1),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const SectionLabel('Tentang'),
          const SizedBox(height: 10),
          StickerCard(
            padding: EdgeInsets.zero,
            child: _NavTile(
              title: 'Privasi & ketentuan',
              value: '',
              icon: Icons.privacy_tip_outlined,
              onTap: () => context.push('/legal'),
            ),
          ),
          const SizedBox(height: 24),
          const SectionLabel('Akun'),
          const SizedBox(height: 10),
          StickerCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                if (!auth.localMode && Env.hasSupabase) ...[
                  _NavTile(
                    title: 'Ubah password',
                    value: '',
                    icon: Icons.lock_outline_rounded,
                    onTap: () => _changePassword(context, ref),
                  ),
                  _line(scheme),
                ],
                _NavTile(
                  title: 'Hapus data lokal',
                  value: '',
                  icon: Icons.delete_sweep_outlined,
                  danger: true,
                  onTap: () => _clearData(context, ref),
                ),
                _line(scheme),
                _NavTile(
                  title: 'Keluar',
                  value: '',
                  icon: Icons.logout_rounded,
                  danger: true,
                  onTap: () async {
                    await ref.read(authProvider.notifier).signOut();
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          Center(
            child: Text(
              'Nook 1.0.0 · MVP',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontSize: 12,
                    color: scheme.onSurface.withValues(alpha: 0.4),
                  ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _line(ColorScheme scheme) => Divider(height: 1, color: scheme.outline);

  Future<void> _editName(BuildContext context, WidgetRef ref, String current) async {
    final controller = TextEditingController(text: current);
    final value = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Ubah nama'),
        content: TextField(
          controller: controller,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(hintText: 'Nama panggilan'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
          TextButton(onPressed: () => Navigator.pop(context, controller.text), child: const Text('Simpan')),
        ],
      ),
    );
    if (value != null && value.trim().isNotEmpty) {
      await ref.read(authProvider.notifier).updateName(value);
    }
  }

  Future<void> _pickNumber(
    BuildContext context,
    WidgetRef ref, {
    required String title,
    required int value,
    required int min,
    required int max,
    required int step,
    required Future<void> Function(int) onSave,
  }) async {
    var current = value;
    final result = await showDialog<int>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Text(title),
          content: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                onPressed: current > min ? () => setState(() => current = (current - step).clamp(min, max)) : null,
                icon: const Icon(Icons.remove_circle_outline_rounded),
              ),
              SizedBox(
                width: 90,
                child: Text(
                  '$current',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
              ),
              IconButton(
                onPressed: current < max ? () => setState(() => current = (current + step).clamp(min, max)) : null,
                icon: const Icon(Icons.add_circle_outline_rounded),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
            TextButton(onPressed: () => Navigator.pop(context, current), child: const Text('Simpan')),
          ],
        ),
      ),
    );
    if (result != null) await onSave(result);
  }

  Future<void> _changePassword(BuildContext context, WidgetRef ref) async {
    final controller = TextEditingController();
    final value = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Password baru'),
        content: TextField(
          controller: controller,
          autofocus: true,
          obscureText: true,
          decoration: const InputDecoration(hintText: 'Minimal 6 karakter'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
          TextButton(onPressed: () => Navigator.pop(context, controller.text), child: const Text('Simpan')),
        ],
      ),
    );
    if (value == null || value.length < 6) return;
    try {
      await ref.read(authProvider.notifier).changePassword(value);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Password diperbarui.')));
      }
    } on AuthFailure catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
      }
    }
  }

  Future<void> _clearData(BuildContext context, WidgetRef ref) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus data lokal?'),
        content: const Text('Riwayat sesi, tugas, dan pengaturan di perangkat ini akan dihapus. Akun cloud tidak terpengaruh.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Batal')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Hapus')),
        ],
      ),
    );
    if (ok != true) return;
    await ref.read(sessionsProvider.notifier).clearAll();
    final tasks = ref.read(tasksProvider);
    for (final task in [...tasks]) {
      await ref.read(tasksProvider.notifier).delete(task.id);
    }
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Data lokal dihapus.')));
    }
  }
}

class _NumberTile extends StatelessWidget {
  const _NumberTile({required this.title, required this.value, required this.onTap});

  final String title;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
        child: Row(
          children: [
            Expanded(child: Text(title, style: Theme.of(context).textTheme.bodyLarge)),
            Text(
              value,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurface.withValues(alpha: 0.55),
                  ),
            ),
            const SizedBox(width: 4),
            Icon(Icons.chevron_right_rounded, size: 18, color: scheme.onSurface.withValues(alpha: 0.3)),
          ],
        ),
      ),
    );
  }
}

class _SwitchTile extends StatelessWidget {
  const _SwitchTile({
    required this.title,
    required this.value,
    required this.onChanged,
    this.subtitle,
  });

  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 10, 12),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Theme.of(context).textTheme.bodyLarge),
                if (subtitle != null)
                  Text(
                    subtitle!,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontSize: 12,
                          color: scheme.onSurface.withValues(alpha: 0.5),
                        ),
                  ),
              ],
            ),
          ),
          Switch(value: value, onChanged: onChanged),
        ],
      ),
    );
  }
}

class _NavTile extends StatelessWidget {
  const _NavTile({
    required this.title,
    required this.value,
    required this.icon,
    required this.onTap,
    this.danger = false,
  });

  final String title;
  final String value;
  final IconData icon;
  final VoidCallback onTap;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = danger ? NookColors.terracotta : scheme.onSurface;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
        child: Row(
          children: [
            Icon(icon, size: 19, color: color.withValues(alpha: 0.75)),
            const SizedBox(width: 12),
            Expanded(child: Text(title, style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: color))),
            if (value.isNotEmpty)
              Text(
                value,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurface.withValues(alpha: 0.5),
                    ),
              ),
            const SizedBox(width: 4),
            Icon(Icons.chevron_right_rounded, size: 18, color: scheme.onSurface.withValues(alpha: 0.3)),
          ],
        ),
      ),
    );
  }
}

class _ThemeChip extends StatelessWidget {
  const _ThemeChip({required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return PressScale(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? scheme.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: selected ? scheme.primary : scheme.outline),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w500,
            color: selected ? scheme.onPrimary : scheme.onSurface.withValues(alpha: 0.7),
          ),
        ),
      ),
    );
  }
}
