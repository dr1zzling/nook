import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/providers.dart';
import '../../../core/env.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/nook_widgets.dart';

class WelcomePage extends ConsumerWidget {
  const WelcomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            const Positioned.fill(child: DotGrid(spacing: 30)),
            Padding(
              padding: const EdgeInsets.fromLTRB(26, 20, 26, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Reveal(child: _Wordmark()),
                  const Spacer(),
                  const Reveal(
                    delay: Duration(milliseconds: 80),
                    child: _HeroMark(),
                  ),
                  const Spacer(),
                  Reveal(
                    delay: const Duration(milliseconds: 140),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Sudut tenang\nuntuk belajar.',
                          style: Theme.of(context).textTheme.displayLarge,
                        ),
                        const SizedBox(height: 14),
                        Text(
                          'Timer fokus, pembatas aplikasi, dan suara yang menemanimu. Semua dalam satu tempat, tanpa berisik.',
                          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                color: scheme.onSurface.withValues(alpha: 0.62),
                              ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 28),
                  Reveal(
                    delay: const Duration(milliseconds: 200),
                    child: Column(
                      children: [
                        NookButton(
                          label: 'Buat akun',
                          icon: Icons.arrow_outward_rounded,
                          onPressed: () => context.go('/register'),
                        ),
                        const SizedBox(height: 12),
                        NookButton(
                          label: 'Masuk ke akun',
                          variant: NookButtonVariant.secondary,
                          onPressed: () => context.go('/login'),
                        ),
                        if (!Env.hasSupabase) ...[
                          const SizedBox(height: 18),
                          _LocalModeCard(
                            onStart: () async {
                              await ref.read(authProvider.notifier).continueLocal();
                            },
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Wordmark extends StatelessWidget {
  const _Wordmark();

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(
          'nook',
          style: Theme.of(context).textTheme.displayMedium?.copyWith(
                fontWeight: FontWeight.w700,
                letterSpacing: -1.4,
              ),
        ),
        Padding(
          padding: const EdgeInsets.only(bottom: 7, left: 2),
          child: Container(
            width: 9,
            height: 9,
            decoration: const BoxDecoration(color: NookColors.lime, shape: BoxShape.circle),
          ),
        ),
      ],
    );
  }
}

class _HeroMark extends StatelessWidget {
  const _HeroMark();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SizedBox(
        width: 240,
        height: 240,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Transform.rotate(
              angle: 0.12,
              child: Container(
                width: 196,
                height: 196,
                decoration: BoxDecoration(
                  color: NookColors.lime,
                  borderRadius: BorderRadius.circular(56),
                ),
              ),
            ),
            Container(
              width: 196,
              height: 196,
              decoration: BoxDecoration(
                color: NookColors.navy,
                shape: BoxShape.circle,
                border: Border.all(color: NookColors.ink.withValues(alpha: 0.2)),
                boxShadow: const [
                  BoxShadow(color: Color(0x1F1B2440), offset: Offset(4, 6)),
                ],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.nightlight_round, color: NookColors.lime, size: 34),
                  const SizedBox(height: 10),
                  Text(
                    'fokus\ndulu',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          color: NookColors.cream,
                          height: 1.05,
                        ),
                  ),
                ],
              ),
            ),
            Positioned(
              right: 4,
              bottom: 26,
              child: Transform.rotate(
                angle: -0.14,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                  decoration: BoxDecoration(
                    color: NookColors.cream,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: NookColors.ink.withValues(alpha: 0.2)),
                  ),
                  child: const Text(
                    '25:00',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, letterSpacing: 0.5),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LocalModeCard extends StatelessWidget {
  const _LocalModeCard({required this.onStart});

  final Future<void> Function() onStart;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: scheme.outline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Supabase belum dikonfigurasi',
            style: Theme.of(context).textTheme.labelLarge,
          ),
          const SizedBox(height: 4),
          Text(
            'Semua data tersimpan di perangkat. Jalankan dengan --dart-define untuk mengaktifkan akun cloud.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurface.withValues(alpha: 0.6),
                ),
          ),
          const SizedBox(height: 10),
          TextButton.icon(
            style: TextButton.styleFrom(padding: EdgeInsets.zero),
            onPressed: onStart,
            icon: const Icon(Icons.play_arrow_rounded, size: 18),
            label: const Text('Mulai tanpa akun'),
          ),
        ],
      ),
    );
  }
}
