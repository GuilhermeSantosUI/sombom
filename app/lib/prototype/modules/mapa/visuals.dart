import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../demo_state.dart';
import '../../design.dart';

/// Synthetic cartography: no remote tiles, GPS, geographic or audio APIs.
class MockNoiseMap extends StatefulWidget {
  const MockNoiseMap({
    super.key,
    required this.reports,
    required this.onRegionTap,
    this.selectedRegionId,
    this.focusRegionId,
    this.heat = true,
    this.interactive = true,
  });
  final List<DemoReport> reports;
  final ValueChanged<String> onRegionTap;
  final String? selectedRegionId, focusRegionId;
  final bool heat, interactive;
  @override
  State<MockNoiseMap> createState() => _MockNoiseMapState();
}

class _MockNoiseMapState extends State<MockNoiseMap> {
  final _transform = TransformationController();
  Size? _viewport;
  static const _world = Size(1000, 1100);
  @override
  void dispose() {
    _transform.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(MockNoiseMap old) {
    super.didUpdateWidget(old);
    if (old.focusRegionId != widget.focusRegionId) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _focus();
      });
    }
  }

  void _focus() {
    final size = _viewport;
    if (size == null) return;
    final fit = widget.interactive
        ? math.min(size.width / _world.width, size.height / _world.height)
        : math.max(size.width / _world.width, size.height / _world.height);
    if (widget.focusRegionId == null) {
      _transform.value = Matrix4.identity()
        ..translateByDouble(
          (size.width - _world.width * fit) / 2,
          (size.height - _world.height * fit) / 2,
          0,
          1,
        )
        ..scaleByDouble(fit, fit, 1, 1);
      return;
    }
    final r = DemoState.region(widget.focusRegionId!);
    final scale = fit * 1.7;
    _transform.value = Matrix4.identity()
      ..translateByDouble(
        size.width / 2 - r.x * _world.width * scale,
        size.height / 2 - r.y * _world.height * scale,
        0,
        1,
      )
      ..scaleByDouble(scale, scale, 1, 1);
  }

  void _zoom(double factor) {
    final size = _viewport;
    if (size == null) return;
    final current = _transform.value.getMaxScaleOnAxis();
    final next = (current * factor).clamp(.05, 2.5);
    final center = size.center(Offset.zero);
    final scene = _transform.toScene(center);
    _transform.value = Matrix4.identity()
      ..translateByDouble(
        center.dx - scene.dx * next,
        center.dy - scene.dy * next,
        0,
        1,
      )
      ..scaleByDouble(next, next, 1, 1);
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final size = Size(constraints.maxWidth, constraints.maxHeight);
      if (_viewport != size) {
        _viewport = size;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _focus();
        });
      }
      final visible = DemoState.regions
          .where((r) => widget.reports.any((p) => p.regionId == r.id))
          .toList();
      final scene = SizedBox(
        width: _world.width,
        height: _world.height,
        child: Stack(
          children: [
            Positioned.fill(
              child: CustomPaint(
                painter: _CityPainter(widget.reports, widget.heat),
              ),
            ),
            for (final r in visible)
              Positioned(
                left: r.x * _world.width - 80,
                top: r.y * _world.height - 32,
                child: Semantics(
                  button: true,
                  label: 'Explorar ${r.name}',
                  child: GestureDetector(
                    onTap: () => widget.onRegionTap(r.id),
                    child: Container(
                      width: 160,
                      padding: const EdgeInsets.symmetric(
                        vertical: 12,
                        horizontal: 8,
                      ),
                      decoration: BoxDecoration(
                        color: Design.acousticBackground.withValues(alpha: .9),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: widget.selectedRegionId == r.id
                              ? Design.magenta
                              : noiseColor(
                                  DemoState.energyAverage(
                                    widget.reports
                                        .where((p) => p.regionId == r.id)
                                        .map((p) => p.level),
                                  ),
                                ),
                          width: 3,
                        ),
                      ),
                      child: Column(
                        children: [
                          Text(
                            r.name,
                            textAlign: TextAlign.center,
                            style: Design.text(
                              22,
                              weight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${DemoState.energyAverage(widget.reports.where((p) => p.regionId == r.id).map((p) => p.level)).round()} dB · ${widget.reports.where((p) => p.regionId == r.id).length}',
                            style: Design.text(20, color: Design.acousticMuted),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      );
      return ClipRect(
        child: Stack(
          children: [
            Positioned.fill(
              child: InteractiveViewer(
                transformationController: _transform,
                constrained: false,
                boundaryMargin: const EdgeInsets.all(150),
                minScale: .05,
                maxScale: 2.5,
                panEnabled: widget.interactive,
                scaleEnabled: widget.interactive,
                trackpadScrollCausesScale: true,
                child: scene,
              ),
            ),
            if (widget.interactive)
              Positioned(
                right: 10,
                bottom: 10,
                child: Column(
                  children: [
                    _control(Icons.add, 'Ampliar mapa', () => _zoom(1.35)),
                    _control(
                      Icons.remove,
                      'Reduzir mapa',
                      () => _zoom(1 / 1.35),
                    ),
                    _control(
                      Icons.center_focus_strong,
                      'Recentralizar mapa',
                      _focus,
                    ),
                  ],
                ),
              ),
            Positioned(
              left: 10,
              bottom: 10,
              child: IgnorePointer(
                child: Container(
                  padding: const EdgeInsets.all(5),
                  color: Design.acousticBackground.withValues(alpha: .85),
                  child: Text(
                    'Mapa ilustrativo · dados simulados',
                    style: Design.text(9, color: Design.acousticMuted),
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    },
  );
  Widget _control(IconData icon, String label, VoidCallback action) => Padding(
    padding: const EdgeInsets.only(top: 4),
    child: SizedBox(
      width: 36,
      height: 36,
      child: IconButton.filledTonal(
        tooltip: label,
        style: IconButton.styleFrom(
          backgroundColor: Design.acousticSurface,
          foregroundColor: Colors.white,
          padding: EdgeInsets.zero,
        ),
        onPressed: action,
        icon: Icon(icon, size: 19),
      ),
    ),
  );
}

class _CityPainter extends CustomPainter {
  _CityPainter(this.reports, this.heat);
  final List<DemoReport> reports;
  final bool heat;
  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = const Color(0xff0f141f),
    );
    // Street grid and block shapes deliberately avoid real geographic coordinates.
    final block = Paint()
      ..color = const Color(0xff172230)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    for (var x = 25.0; x < size.width; x += 56) {
      for (var y = 20.0; y < size.height; y += 65) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(x, y, 42, 51),
            const Radius.circular(3),
          ),
          block,
        );
      }
    }
    final road = Paint()
      ..color = const Color(0xff273344)
      ..strokeWidth = 9;
    for (final pair in [
      (const Offset(-50, 1050), const Offset(1000, 80)),
      (const Offset(0, 230), const Offset(1000, 850)),
      (const Offset(120, 0), const Offset(850, 1100)),
    ]) {
      canvas.drawLine(pair.$1, pair.$2, road);
      canvas.drawLine(
        pair.$1,
        pair.$2,
        Paint()
          ..color = const Color(0xff121b28)
          ..strokeWidth = 5,
      );
    }
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(310, 730, 180, 150),
        const Radius.circular(25),
      ),
      Paint()..color = const Color(0xff142b25),
    );
    if (heat) {
      for (final r in reports) {
        final region = DemoState.region(r.regionId);
        final hash = r.id.codeUnits.fold(0, (a, b) => a * 31 + b) & 0xffff;
        final position = Offset(
          region.x * size.width + (hash % 65 - 32),
          region.y * size.height + ((hash ~/ 65) % 65 - 32),
        );
        final radius = 90.0 + r.level * 1.2;
        canvas.drawCircle(
          position,
          radius,
          Paint()
            ..shader = RadialGradient(
              colors: [
                noiseColor(r.level).withValues(alpha: .95),
                noiseColor(r.level).withValues(alpha: .5),
                noiseColor(r.level).withValues(alpha: 0),
              ],
              stops: const [0, .35, 1],
            ).createShader(Rect.fromCircle(center: position, radius: radius))
            ..blendMode = BlendMode.plus,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_CityPainter old) =>
      old.reports != reports || old.heat != heat;
}
