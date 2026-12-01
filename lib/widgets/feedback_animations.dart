import 'dart:math';

import 'package:flutter/material.dart';

/// Wraps [child] and performs a damped horizontal shake when [controller] runs.
class ShakeTransition extends StatelessWidget {
  const ShakeTransition({
    super.key,
    required this.animation,
    required this.child,
    this.amplitude = 14,
  });

  final Animation<double> animation;
  final Widget child;
  final double amplitude;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        final t = animation.value;
        // 3 damped oscillations over t in [0, 1]
        final offset = sin(t * pi * 6) * amplitude * (1.0 - t);
        return Transform.translate(
          offset: Offset(offset, 0),
          child: child,
        );
      },
      child: child,
    );
  }
}

/// Paints radiating celebratory sparkles when [progress] runs from 0 -> 1.
class SparkleBurstOverlay extends StatelessWidget {
  const SparkleBurstOverlay({
    super.key,
    required this.progress,
    required this.color,
  });

  final Animation<double> progress;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: progress,
        builder: (context, _) {
          if (progress.value == 0 || progress.value == 1) {
            return const SizedBox.shrink();
          }
          return CustomPaint(
            painter: _SparklePainter(
              progress: progress.value,
              baseColor: color,
            ),
          );
        },
      ),
    );
  }
}

class _SparklePainter extends CustomPainter {
  _SparklePainter({
    required this.progress,
    required this.baseColor,
  });

  final double progress;
  final Color baseColor;

  static const _palette = [
    Color(0xFF10B981),
    Color(0xFF34D399),
    Color(0xFF6366F1),
    Color(0xFFF59E0B),
    Color(0xFF38BDF8),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final maxRadius = min(size.width, size.height) * 0.52;
    final eased = Curves.easeOutCubic.transform(progress);
    final opacity = (1.0 - Curves.easeIn.transform(progress)).clamp(0.0, 1.0);

    // Expanding soft ring
    final ringPaint = Paint()
      ..color = baseColor.withValues(alpha: opacity * 0.25)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3 * (1 - eased) + 1;
    canvas.drawCircle(center, maxRadius * eased, ringPaint);

    // 14 radial particles
    const count = 14;
    for (var i = 0; i < count; i++) {
      final angle = (i * 2 * pi / count) + 0.15;
      final distance = maxRadius * (0.35 + 0.65 * eased) * (i.isEven ? 1.0 : 0.78);
      final pos = Offset(
        center.dx + cos(angle) * distance,
        center.dy + sin(angle) * distance,
      );
      final particleColor = _palette[i % _palette.length].withValues(alpha: opacity);
      final paint = Paint()..color = particleColor;
      final radius = (i.isEven ? 5.0 : 3.5) * (1.0 - progress * 0.55);
      canvas.drawCircle(pos, radius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _SparklePainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
