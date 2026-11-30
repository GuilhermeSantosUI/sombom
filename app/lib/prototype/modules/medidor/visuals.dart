import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../design.dart';

class NoiseGauge extends StatelessWidget {
  const NoiseGauge({super.key, required this.level, required this.active});
  final int level;
  final bool active;
  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Nível simulado: $level decibéis',
    child: SizedBox(
      width: 240,
      height: 240,
      child: CustomPaint(
        painter: _GaugePainter(level),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '$level',
                style: Design.text(
                  56,
                  weight: FontWeight.w800,
                  color: Colors.white,
                  height: 1,
                ),
              ),
              Text('dB', style: Design.text(18, color: Design.acousticMuted)),
              const SizedBox(height: 8),
              Text(
                active ? 'SIMULAÇÃO' : 'DEMONSTRAÇÃO',
                style: Design.text(9, color: Design.acousticMuted),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _GaugePainter extends CustomPainter {
  _GaugePainter(this.level);
  final int level;
  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    canvas.drawCircle(center, 119, Paint()..color = Design.acousticSurface);
    canvas.drawCircle(
      center,
      119,
      Paint()
        ..color = Design.border
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
    final rect = Rect.fromCircle(center: center, radius: 108);
    const start = math.pi * .75, sweep = math.pi * 1.5;
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round;
    for (final segment in [
      (0.0, .45, Design.green),
      (.45, .64, Design.yellow),
      (.64, 1.0, Design.red),
    ]) {
      canvas.drawArc(
        rect,
        start + sweep * segment.$1,
        sweep * (segment.$2 - segment.$1) - .045,
        false,
        p..color = segment.$3.withValues(alpha: .4),
      );
    }
    final fraction = (level / 110).clamp(0.0, 1.0);
    canvas.drawArc(
      rect,
      start,
      sweep * fraction,
      false,
      p..color = noiseColor(level),
    );
    final angle = start + sweep * fraction;
    final point = center + Offset(math.cos(angle) * 108, math.sin(angle) * 108);
    canvas.drawCircle(
      point,
      11,
      Paint()..color = noiseColor(level).withValues(alpha: .18),
    );
    canvas.drawCircle(point, 5, Paint()..color = noiseColor(level));
  }

  @override
  bool shouldRepaint(_GaugePainter old) => old.level != level;
}

class NoiseChart extends StatelessWidget {
  const NoiseChart({super.key, required this.samples});
  final List<int> samples;
  @override
  Widget build(BuildContext context) => SizedBox(
    height: 90,
    child: CustomPaint(
      painter: _ChartPainter(List.of(samples)),
      size: Size.infinite,
    ),
  );
}

class _ChartPainter extends CustomPainter {
  _ChartPainter(this.samples);
  final List<int> samples;
  @override
  void paint(Canvas canvas, Size size) {
    for (final v in [30, 50, 70, 100]) {
      final y = size.height - (v - 25) / 80 * size.height;
      canvas.drawLine(
        Offset(0, y),
        Offset(size.width, y),
        Paint()
          ..color = Design.border
          ..strokeWidth = .5,
      );
    }
    if (samples.isEmpty) return;
    final values = samples.length > 60
        ? samples.sublist(samples.length - 60)
        : samples;
    final path = Path();
    for (var i = 0; i < values.length; i++) {
      final point = Offset(
        i / math.max(values.length - 1, 1) * size.width,
        size.height - (values[i] - 25) / 80 * size.height,
      );
      if (i == 0) {
        path.moveTo(point.dx, point.dy);
      } else {
        path.lineTo(point.dx, point.dy);
      }
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = Design.magenta
        ..strokeWidth = 2.5
        ..style = PaintingStyle.stroke
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_ChartPainter old) => true;
}
