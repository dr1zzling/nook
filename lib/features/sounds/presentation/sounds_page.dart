import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/nook_widgets.dart';
import '../application/sound_controller.dart';
import '../data/sound_catalog.dart';

class SoundsPage extends ConsumerStatefulWidget {
  const SoundsPage({super.key});

  @override
  ConsumerState<SoundsPage> createState() => _SoundsPageState();
}

class _SoundsPageState extends ConsumerState<SoundsPage> {
  SoundGroup _group = SoundGroup.noise;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final sound = ref.watch(soundProvider);
    final settings = ref.watch(settingsProvider);
    final tracks = soundTracks.where((t) => t.group == _group).toList();

    return SafeArea(
      child: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
              children: [
                Text('Suara', style: Theme.of(context).textTheme.displayMedium),
                const SizedBox(height: 6),
                Text(
                  'Latar yang menutup distraksi, bukan menambahnya.',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: scheme.onSurface.withValues(alpha: 0.6),
                      ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    for (final group in SoundGroup.values)
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: _GroupChip(
                          label: switch (group) {
                            SoundGroup.binaural => 'Binaural',
                            SoundGroup.noise => 'Noise',
                            SoundGroup.ambient => 'Alam',
                          },
                          selected: group == _group,
                          onTap: () => setState(() => _group = group),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 18),
                for (final track in tracks) ...[
                  _TrackCard(
                    track: track,
                    active: sound.trackId == track.id,
                    playing: sound.trackId == track.id && sound.playing,
                    loading: sound.trackId == track.id && sound.loading,
                    onTap: () => ref.read(soundProvider.notifier).toggle(track),
                  ),
                  const SizedBox(height: 10),
                ],
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: scheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: scheme.outline),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.info_outline_rounded, size: 17, color: scheme.onSurface.withValues(alpha: 0.45)),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          _group == SoundGroup.binaural
                              ? 'Binaural paling terasa dengan headphone. Tanpa headphone tetap aman didengar. '
                                  'Nook tidak menjanjikan frekuensi tertentu meningkatkan konsentrasi.'
                              : 'Audio bersifat opsional. Nook tidak menjanjikan frekuensi tertentu meningkatkan konsentrasi.',
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                fontSize: 12.5,
                                color: scheme.onSurface.withValues(alpha: 0.55),
                              ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (sound.trackId != null)
            _NowPlaying(
              sleepMinutes: settings.sleepTimerMinutes,
              onSleep: (m) {
                ref.read(soundProvider.notifier).setSleepTimer(m);
                ref.read(settingsProvider.notifier).update(sleepTimerMinutes: m);
              },
            ),
        ],
      ),
    );
  }
}

class _GroupChip extends StatelessWidget {
  const _GroupChip({required this.label, required this.selected, required this.onTap});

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
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
        decoration: BoxDecoration(
          color: selected ? scheme.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: selected ? scheme.primary : scheme.outline),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: selected ? scheme.onPrimary : scheme.onSurface.withValues(alpha: 0.7),
          ),
        ),
      ),
    );
  }
}

class _TrackCard extends StatelessWidget {
  const _TrackCard({
    required this.track,
    required this.active,
    required this.playing,
    required this.loading,
    required this.onTap,
  });

  final SoundTrack track;
  final bool active;
  final bool playing;
  final bool loading;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return StickerCard(
      color: active ? NookColors.lime : null,
      padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
      onTap: onTap,
      shadow: active,
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: active ? NookColors.ink : scheme.surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: scheme.outline),
            ),
            child: Icon(
              switch (track.group) {
                SoundGroup.binaural => Icons.ssid_chart_rounded,
                SoundGroup.noise => Icons.blur_on_rounded,
                SoundGroup.ambient => Icons.forest_outlined,
              },
              size: 20,
              color: active ? NookColors.lime : scheme.onSurface.withValues(alpha: 0.6),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  track.name,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 1),
                Text(
                  track.subtitle,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontSize: 12,
                        color: scheme.onSurface.withValues(alpha: active ? 0.65 : 0.5),
                      ),
                ),
              ],
            ),
          ),
          SizedBox(
            width: 42,
            height: 42,
            child: loading
                ? const Padding(
                    padding: EdgeInsets.all(12),
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : IconButton(
                    onPressed: onTap,
                    icon: Icon(
                      playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
                      size: 24,
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _NowPlaying extends ConsumerWidget {
  const _NowPlaying({required this.sleepMinutes, required this.onSleep});

  final int sleepMinutes;
  final ValueChanged<int> onSleep;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final sound = ref.watch(soundProvider);
    final track = trackById(sound.trackId);

    return Container(
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 12),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        border: Border(top: BorderSide(color: scheme.outline)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              _Waveform(playing: sound.playing),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      track?.name ?? 'Tidak ada',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
                    ),
                    Text(
                      sound.sleepAt == null
                          ? 'Diputar berulang'
                          : 'Berhenti otomatis sesuai timer',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontSize: 11.5,
                            color: scheme.onSurface.withValues(alpha: 0.5),
                          ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: () => ref.read(soundProvider.notifier).stop(),
                icon: const Icon(Icons.close_rounded, size: 20),
                tooltip: 'Matikan suara',
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Icon(Icons.volume_down_rounded, size: 18, color: scheme.onSurface.withValues(alpha: 0.5)),
              Expanded(
                child: Slider(
                  value: sound.volume,
                  onChanged: (v) => ref.read(soundProvider.notifier).setVolume(v),
                ),
              ),
              Text(
                '${(sound.volume * 100).round()}%',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontSize: 12,
                      color: scheme.onSurface.withValues(alpha: 0.5),
                    ),
              ),
            ],
          ),
          Row(
            children: [
              Text(
                'Timer tidur',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontSize: 12,
                      color: scheme.onSurface.withValues(alpha: 0.5),
                    ),
              ),
              const Spacer(),
              for (final m in const [0, 15, 30, 60])
                Padding(
                  padding: const EdgeInsets.only(left: 6),
                  child: _SleepChip(
                    label: m == 0 ? 'Mati' : '${m}m',
                    selected: sleepMinutes == m,
                    onTap: () => onSleep(m),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SleepChip extends StatelessWidget {
  const _SleepChip({required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return PressScale(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? scheme.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: selected ? scheme.primary : scheme.outline),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w500,
            color: selected ? scheme.onPrimary : scheme.onSurface.withValues(alpha: 0.6),
          ),
        ),
      ),
    );
  }
}

class _Waveform extends StatefulWidget {
  const _Waveform({required this.playing});

  final bool playing;

  @override
  State<_Waveform> createState() => _WaveformState();
}

class _WaveformState extends State<_Waveform> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );

  @override
  void initState() {
    super.initState();
    if (widget.playing) _controller.repeat();
  }

  @override
  void didUpdateWidget(covariant _Waveform oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.playing && !_controller.isAnimating) {
      _controller.repeat();
    } else if (!widget.playing && _controller.isAnimating) {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 44,
      height: 34,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          return Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              for (var i = 0; i < 4; i++)
                Container(
                  width: 5,
                  height: 8 +
                      22 *
                          (widget.playing
                              ? 0.5 + 0.5 * math.sin((_controller.value * 2 * math.pi) + i * 1.1)
                              : 0.25 + i * 0.1),
                  decoration: BoxDecoration(
                    color: NookColors.navy,
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
