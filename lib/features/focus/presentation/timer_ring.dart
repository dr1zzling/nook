import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';

class TimerRing extends StatefulWidget {
  const TimerRing({
    super.key,
    required this.progress,
    required this.time,
    required this.phase,
    required this.running,
    this.countUp = false,
    this.caption,
    this.size = 292,
  });

  final double progress;
  final String time;
  final String phase;
  final bool running;
  final bool countUp;
  final String? caption;
  final double size;

  @override
  State<TimerRing> createState() => _TimerRingState();
}

class _TimerRingState extends State<TimerRing> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 6),
  );

  @override
  void initState() {
    super.initState();
    if (widget.running) _controller.repeat();
  }

  @override
  void didUpdateWidget(covariant TimerRing oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.running && !_controller.isAnimating) {
      _controller.repeat();
    } else if (!widget.running && _controller.isAnimating) {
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
    final scheme = Theme.of(context).colorScheme;
    final dark = Theme.of(context).brightness == Brightness.dark;

    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final pulse = widget.running ? 0.5 + 0.5 * math.sin(_controller.value * math.pi * 2) : 0.0;
          return Stack(
            alignment: Alignment.center,
            children: [
              Transform.scale(
                scale: 1 + pulse * 0.03,
                child: Container(
                  width: widget.size * 0.86,
                  height: widget.size * 0.86,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: (dark ? NookColors.periwinkle : NookColors.navy)
                        .withValues(alpha: 0.05 + pulse * 0.05),
                  ),
                ),
              ),
              CustomPaint(
                size: Size.square(widget.size),
                painter: _RingPainter(
                  progress: widget.progress,
                  rotation: _controller.value,
                  countUp: widget.countUp,
                  running: widget.running,
                  track: scheme.outline.withValues(alpha: dark ? 0.9 : 1),
                  tick: scheme.onSurface.withValues(alpha: 0.16),
                  start: NookColors.periwinkle,
                  end: NookColors.lime,
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    widget.phase.toUpperCase(),
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: scheme.onSurface.withValues(alpha: 0.5),
                        ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    widget.time,
                    style: Theme.of(context).textTheme.displayLarge?.copyWith(
                          fontSize: 58,
                          height: 1,
                          fontFeatures: tabularFigures,
                        ),
                  ),
                  if (widget.caption != null) ...[
                    const SizedBox(height: 10),
                    Text(
                      widget.caption!,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: scheme.onSurface.withValues(alpha: 0.55),
                          ),
                    ),
                  ],
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({
    required this.progress,
    required this.rotation,
    required this.countUp,
    required this.running,
    required this.track,
    required this.tick,
    required this.start,
    required this.end,
  });

  final double progress;
  final double rotation;
  final bool countUp;
  final bool running;
  final Color track;
  final Color tick;
  final Color start;
  final Color end;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.width / 2 - 16;

    final trackPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 12
      ..color = track;
    canvas.drawCircle(center, radius, trackPaint);

    // Tanda menit halus di luar cincin.
    final tickPaint = Paint()
      ..strokeWidth = 1.4
      ..strokeCap = StrokeCap.round
      ..color = tick;
    for (var i = 0; i < 60; i++) {
      final a = (i / 60) * math.pi * 2 - math.pi / 2;
      final long = i % 5 == 0;
      final r1 = radius + 12;
      final r2 = radius + (long ? 20 : 16);
      canvas.drawLine(
        center + Offset(math.cos(a) * r1, math.sin(a) * r1),
        center + Offset(math.cos(a) * r2, math.sin(a) * r2),
        tickPaint,
      );
    }

    final arcPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 12
      ..strokeCap = StrokeCap.round
      ..shader = SweepGradient(
        colors: [start, end, start],
        stops: const [0, 0.6, 1],
        transform: const GradientRotation(-math.pi / 2),
      ).createShader(Rect.fromCircle(center: center, radius: radius));

    if (countUp) {
      if (!running) return;
      final base = rotation * math.pi * 2 - math.pi / 2;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        base,
        math.pi * 0.35,
        false,
        arcPaint,
      );
      return;
    }

    if (progress <= 0) return;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      math.pi * 2 * progress,
      false,
      arcPaint,
    );
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.progress != progress ||
      old.rotation != rotation ||
      old.running != running ||
      old.countUp != countUp ||
      old.track != track;
}
