import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/nook_widgets.dart';
import '../data/blocker_service.dart';

class BlockerPage extends ConsumerStatefulWidget {
  const BlockerPage({super.key});

  @override
  ConsumerState<BlockerPage> createState() => _BlockerPageState();
}

class _BlockerPageState extends ConsumerState<BlockerPage> with WidgetsBindingObserver {
  final _search = TextEditingController();
  bool _allowlistTab = false;
  String _query = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(blockerProvider.notifier).refresh();
      ref.read(blockerProvider.notifier).loadApps();
    });
    _search.addListener(() => setState(() => _query = _search.text.trim().toLowerCase()));
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _search.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      ref.read(blockerProvider.notifier).refresh();
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final blocker = ref.watch(blockerProvider);
    final selected = _allowlistTab ? blocker.allowlist : blocker.blocked;

    final apps = blocker.apps
        .where((a) =>
            _query.isEmpty ||
            a.label.toLowerCase().contains(_query) ||
            a.packageName.toLowerCase().contains(_query))
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pembatas aplikasi'),
        leading: IconButton(
          onPressed: () => Navigator.of(context).maybePop(),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        actions: [
          IconButton(
            tooltip: 'Muat ulang',
            onPressed: () async {
              await ref.read(blockerProvider.notifier).refresh();
            },
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: !blocker.status.supported
            ? Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
                child: Align(
                  alignment: Alignment.topCenter,
                  child: _StatusCard(blocker: blocker),
                ),
              )
            : Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _StatusCard(blocker: blocker),
                  _BatteryCard(status: blocker.status),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
              child: Row(
                children: [
                  Expanded(
                    child: _TabChip(
                      label: 'Dibatasi · ${blocker.blocked.length}',
                      selected: !_allowlistTab,
                      onTap: () => setState(() => _allowlistTab = false),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _TabChip(
                      label: 'Selalu diizinkan · ${blocker.allowlist.length}',
                      selected: _allowlistTab,
                      onTap: () => setState(() => _allowlistTab = true),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
              child: TextField(
                controller: _search,
                decoration: const InputDecoration(
                  hintText: 'Cari aplikasi',
                  prefixIcon: Icon(Icons.search_rounded, size: 20),
                  isDense: true,
                ),
              ),
            ),
            Expanded(
              child: blocker.loadingApps
                      ? const Center(child: CircularProgressIndicator())
                      : apps.isEmpty
                          ? EmptyState(
                              icon: Icons.apps_rounded,
                              title: blocker.appsLoaded ? 'Tidak ada aplikasi yang cocok' : 'Daftar belum dimuat',
                              message: blocker.appsLoaded
                                  ? 'Coba kata kunci lain.'
                                  : 'Muat daftar aplikasi terpasang untuk memilih yang ingin dibatasi.',
                              action: blocker.appsLoaded
                                  ? null
                                  : NookButton(
                                      label: 'Muat aplikasi',
                                      expand: false,
                                      onPressed: () => ref.read(blockerProvider.notifier).loadApps(),
                                    ),
                            )
                          : ListView.builder(
                              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                              itemCount: apps.length,
                              itemBuilder: (context, i) {
                                final app = apps[i];
                                final active = selected.contains(app.packageName);
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 8),
                                  child: InkWell(
                                    borderRadius: BorderRadius.circular(16),
                                    onTap: () {
                                      final controller = ref.read(blockerProvider.notifier);
                                      _allowlistTab
                                          ? controller.toggleAllowed(app.packageName)
                                          : controller.toggleBlocked(app.packageName);
                                    },
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                      decoration: BoxDecoration(
                                        color: active
                                            ? (_allowlistTab ? NookColors.periwinkle.withValues(alpha: 0.25) : NookColors.lime)
                                            : scheme.surfaceContainerHighest,
                                        borderRadius: BorderRadius.circular(16),
                                        border: Border.all(color: scheme.outline),
                                      ),
                                      child: Row(
                                        children: [
                                          _AppIcon(app: app),
                                          const SizedBox(width: 12),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  app.label,
                                                  maxLines: 1,
                                                  overflow: TextOverflow.ellipsis,
                                                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                                        fontWeight: FontWeight.w500,
                                                      ),
                                                ),
                                                Text(
                                                  app.packageName,
                                                  maxLines: 1,
                                                  overflow: TextOverflow.ellipsis,
                                                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                                        fontSize: 10.5,
                                                        color: scheme.onSurface.withValues(alpha: 0.45),
                                                      ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          AnimatedContainer(
                                            duration: const Duration(milliseconds: 180),
                                            width: 24,
                                            height: 24,
                                            decoration: BoxDecoration(
                                              color: active ? scheme.primary : Colors.transparent,
                                              borderRadius: BorderRadius.circular(8),
                                              border: Border.all(
                                                color: active ? scheme.primary : scheme.onSurface.withValues(alpha: 0.25),
                                              ),
                                            ),
                                            child: active
                                                ? Icon(Icons.check_rounded, size: 16, color: scheme.onPrimary)
                                                : null,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
              child: Text(
                'Telepon, kontak darurat, dan jam selalu diizinkan. Pemblokiran memakai AccessibilityService; '
                'Google Play membatasi penggunaan izin ini, jadi uji kebijakan sebelum rilis publik.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontSize: 11,
                      color: scheme.onSurface.withValues(alpha: 0.4),
                    ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusCard extends ConsumerWidget {
  const _StatusCard({required this.blocker});

  final BlockerState blocker;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final status = blocker.status;

    if (!status.supported) {
      return _Card(
        color: scheme.surfaceContainerHighest,
        icon: Icons.phone_android_rounded,
        title: 'Tidak didukung di perangkat ini',
        message: 'Nook tetap bisa dipakai untuk timer dan suara. Pembatas aplikasi hanya aktif di Android.',
      );
    }

    if (!status.accessibilityEnabled) {
      return _Card(
        color: NookColors.terracotta.withValues(alpha: 0.12),
        icon: Icons.lock_open_rounded,
        title: 'Izin aksesibilitas belum aktif',
        message: 'Tanpa izin ini, Nook tidak bisa menahan aplikasi yang kamu pilih. Buka pengaturan, pilih Nook, lalu aktifkan.',
        action: NookButton(
          label: 'Buka pengaturan',
          variant: NookButtonVariant.secondary,
          expand: false,
          onPressed: () => ref.read(blockerProvider.notifier).openSettings(),
        ),
      );
    }

    return _Card(
      color: NookColors.lime.withValues(alpha: 0.5),
      icon: Icons.verified_user_outlined,
      title: 'Pembatas siap',
      message: status.blocking
          ? 'Sedang aktif menahan aplikasi pilihanmu.'
          : 'Akan aktif otomatis saat sesi fokus dimulai.',
    );
  }
}

class _BatteryCard extends ConsumerWidget {
  const _BatteryCard({required this.status});

  final BlockerStatus status;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!status.supported || !status.accessibilityEnabled || status.batteryUnrestricted) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: _Card(
        color: NookColors.periwinkle.withValues(alpha: 0.22),
        icon: Icons.battery_saver_outlined,
        title: 'Izinkan Nook tetap berjalan',
        message: 'Beberapa pabrikan mematikan aplikasi saat layar mati. Buka pengaturan baterai, '
            'pilih Nook, lalu jadikan Tidak dibatasi / Unrestricted.',
        action: NookButton(
          label: 'Pengaturan baterai',
          variant: NookButtonVariant.secondary,
          expand: false,
          onPressed: () => ref.read(blockerProvider.notifier).openBatterySettings(),
        ),
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({
    required this.color,
    required this.icon,
    required this.title,
    required this.message,
    this.action,
  });

  final Color color;
  final IconData icon;
  final String title;
  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Theme.of(context).colorScheme.outline),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18),
              const SizedBox(width: 8),
              Expanded(child: Text(title, style: Theme.of(context).textTheme.titleMedium)),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            message,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
                ),
          ),
          if (action != null) ...[
            const SizedBox(height: 12),
            action!,
          ],
        ],
      ),
    );
  }
}

class _TabChip extends StatelessWidget {
  const _TabChip({required this.label, required this.selected, required this.onTap});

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
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? scheme.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: selected ? scheme.primary : scheme.outline),
        ),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: selected ? scheme.onPrimary : scheme.onSurface.withValues(alpha: 0.65),
          ),
        ),
      ),
    );
  }
}

class _AppIcon extends StatelessWidget {
  const _AppIcon({required this.app});

  final InstalledApp app;

  @override
  Widget build(BuildContext context) {
    final fallback = Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.mistOrSurface,
        borderRadius: BorderRadius.circular(10),
      ),
      alignment: Alignment.center,
      child: Text(
        app.label.isEmpty ? '?' : app.label.substring(0, 1).toUpperCase(),
        style: Theme.of(context).textTheme.titleMedium,
      ),
    );

    if (app.icon == null) return fallback;
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: Image.memory(
        app.icon!,
        width: 36,
        height: 36,
        gaplessPlayback: true,
        errorBuilder: (_, _, _) => fallback,
      ),
    );
  }
}

extension on ColorScheme {
  Color get mistOrSurface => brightness == Brightness.dark ? surface : NookColors.mist;
}
