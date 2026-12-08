import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/nook_widgets.dart';

class OnboardingPage extends ConsumerStatefulWidget {
  const OnboardingPage({super.key});

  @override
  ConsumerState<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends ConsumerState<OnboardingPage> {
  final _controller = PageController();
  int _page = 0;

  static const _slides = [
    (
      title: 'Fokus punya batas.\nBukan tanpa akhir.',
      body: 'Pilih ritme yang cocok: Pomodoro, 52/17, Flowtime, atau Deep Work. Timer berjalan walau layar mati.',
      poster: _PosterKind.timer,
    ),
    (
      title: 'Aplikasi pengganggu,\nditahan dulu.',
      body: 'Pilih aplikasi yang ingin kamu batasi. Saat fokus dimulai, Nook menjaganya. Saat istirahat, semuanya bebas lagi.',
      poster: _PosterKind.blocker,
    ),
    (
      title: 'Belajar punya jejak\nyang bisa dilihat.',
      body: 'Menit fokus, sesi selesai, dan streak harian tercatat rapi. Bukan untuk pamer, untuk tahu kamu berkembang.',
      poster: _PosterKind.stats,
    ),
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _next() async {
    if (_page == _slides.length - 1) {
      await ref.read(onboardingProvider.notifier).complete();
      if (mounted) context.go('/welcome');
      return;
    }
    await _controller.nextPage(
      duration: const Duration(milliseconds: 420),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final last = _page == _slides.length - 1;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 12, 16, 0),
              child: Row(
                children: [
                  Text(
                    'nook',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.6,
                        ),
                  ),
                  const SizedBox(width: 4),
                  Container(
                    width: 6,
                    height: 6,
                    margin: const EdgeInsets.only(top: 8),
                    decoration: const BoxDecoration(color: NookColors.lime, shape: BoxShape.circle),
                  ),
                  const Spacer(),
                  TextButton(
                    onPressed: () async {
                      await ref.read(onboardingProvider.notifier).complete();
                      if (context.mounted) context.go('/welcome');
                    },
                    child: Text(
                      'Lewati',
                      style: TextStyle(color: scheme.onSurface.withValues(alpha: 0.55)),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _controller,
                itemCount: _slides.length,
                onPageChanged: (i) => setState(() => _page = i),
                itemBuilder: (context, i) {
                  final slide = _slides[i];
                  return Padding(
                    padding: const EdgeInsets.fromLTRB(24, 8, 24, 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Center(
                            child: Reveal(
                              key: ValueKey(i),
                              child: _Poster(kind: slide.poster),
                            ),
                          ),
                        ),
                        const SizedBox(height: 28),
                        Text(
                          slide.title,
                          style: Theme.of(context).textTheme.displayMedium?.copyWith(height: 1.1),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          slide.body,
                          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                color: scheme.onSurface.withValues(alpha: 0.62),
                              ),
                        ),
                        const SizedBox(height: 8),
                      ],
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 20),
              child: Row(
                children: [
                  for (var i = 0; i < _slides.length; i++)
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 260),
                      margin: const EdgeInsets.only(right: 6),
                      width: i == _page ? 26 : 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: i == _page ? scheme.primary : scheme.outline,
                        borderRadius: BorderRadius.circular(99),
                      ),
                    ),
                  const Spacer(),
                  NookButton(
                    label: last ? 'Mulai' : 'Lanjut',
                    icon: last ? Icons.arrow_forward_rounded : null,
                    expand: false,
                    onPressed: _next,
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

enum _PosterKind { timer, blocker, stats }

class _Poster extends StatelessWidget {
  const _Poster({required this.kind});

  final _PosterKind kind;

  @override
  Widget build(BuildContext context) {
    return switch (kind) {
      _PosterKind.timer => const _TimerPoster(),
      _PosterKind.blocker => const _BlockerPoster(),
      _PosterKind.stats => const _StatsPoster(),
    };
  }
}

class _TimerPoster extends StatelessWidget {
  const _TimerPoster();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 280,
      height: 300,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Transform.rotate(
            angle: -0.08,
            child: Container(
              width: 240,
              height: 240,
              decoration: BoxDecoration(
                color: NookColors.periwinkle,
                borderRadius: BorderRadius.circular(48),
                border: Border.all(color: NookColors.ink.withValues(alpha: 0.15)),
              ),
            ),
          ),
          Transform.rotate(
            angle: 0.05,
            child: Container(
              width: 216,
              height: 216,
              decoration: BoxDecoration(
                color: NookColors.cream,
                shape: BoxShape.circle,
                border: Border.all(color: NookColors.ink, width: 1.4),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '25:00',
                    style: Theme.of(context).textTheme.displayLarge?.copyWith(
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                  ),
                  const SizedBox(height: 6),
                  const Pill('Fokus', color: NookColors.lime),
                ],
              ),
            ),
          ),
          Positioned(
            top: 18,
            right: 6,
            child: Transform.rotate(
              angle: 0.3,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: NookColors.lime,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: NookColors.ink.withValues(alpha: 0.2)),
                ),
                child: const Text('3 sesi', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BlockerPoster extends StatelessWidget {
  const _BlockerPoster();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 280,
      height: 300,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            left: 10,
            top: 26,
            child: Transform.rotate(
              angle: -0.1,
              child: _appTile('Instagram', NookColors.terracotta, locked: true),
            ),
          ),
          Positioned(
            right: 6,
            top: 96,
            child: Transform.rotate(
              angle: 0.08,
              child: _appTile('TikTok', NookColors.ink, locked: true),
            ),
          ),
          Positioned(
            left: 40,
            bottom: 34,
            child: Transform.rotate(
              angle: -0.04,
              child: _appTile('YouTube', NookColors.navy, locked: true),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: NookColors.lime,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: NookColors.ink.withValues(alpha: 0.2)),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.lock_outline_rounded, size: 16, color: NookColors.ink),
                SizedBox(width: 6),
                Text('Fokus dijaga', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w500)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _appTile(String name, Color color, {bool locked = false}) {
    return Container(
      width: 150,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: NookColors.cream,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: NookColors.ink.withValues(alpha: 0.18)),
        boxShadow: const [BoxShadow(color: Color(0x1A364C84), offset: Offset(3, 4))],
      ),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(10)),
            child: Icon(locked ? Icons.block_rounded : Icons.apps_rounded, size: 17, color: Colors.white),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatsPoster extends StatelessWidget {
  const _StatsPoster();

  @override
  Widget build(BuildContext context) {
    const values = [0.35, 0.62, 0.28, 0.85, 0.5, 0.95, 0.42];
    const days = ['S', 'S', 'R', 'K', 'J', 'S', 'M'];

    return Container(
      width: 280,
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 18),
      decoration: BoxDecoration(
        color: NookColors.navy,
        borderRadius: BorderRadius.circular(28),
        boxShadow: const [BoxShadow(color: Color(0x1F364C84), offset: Offset(4, 6))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Minggu ini',
            style: TextStyle(color: Color(0xB3FFFDF5), fontSize: 12, letterSpacing: 1.2),
          ),
          const SizedBox(height: 6),
          const Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '7j 40m',
                style: TextStyle(color: NookColors.cream, fontSize: 30, fontWeight: FontWeight.w600),
              ),
              SizedBox(width: 8),
              Padding(
                padding: EdgeInsets.only(bottom: 6),
                child: Pill('+18%', color: NookColors.lime),
              ),
            ],
          ),
          const SizedBox(height: 22),
          SizedBox(
            height: 120,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (var i = 0; i < values.length; i++) ...[
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TweenAnimationBuilder<double>(
                          tween: Tween(begin: 0, end: values[i]),
                          duration: Duration(milliseconds: 600 + i * 70),
                          curve: Curves.easeOutCubic,
                          builder: (context, v, _) => Container(
                            height: 92 * v,
                            decoration: BoxDecoration(
                              color: i == 5 ? NookColors.lime : NookColors.periwinkle.withValues(alpha: 0.55),
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          days[i],
                          style: const TextStyle(color: Color(0x99FFFDF5), fontSize: 10),
                        ),
                      ],
                    ),
                  ),
                  if (i != values.length - 1) const SizedBox(width: 7),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
