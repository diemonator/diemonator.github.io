import 'dart:math' as math;
import 'dart:ui' show PointMode;

import 'package:material_ui/material_ui.dart';

import 'motion.dart';

/// Page backdrop: slowly drifting colour glows over a faint dot grid.
///
/// Every page carries its own, so pages are opaque and a page transition can
/// clip the incoming one over the outgoing one without a fade.
class AuroraBackground extends StatefulWidget {
  const AuroraBackground({required this.child, super.key});

  final Widget child;

  @override
  State<AuroraBackground> createState() => _AuroraBackgroundState();
}

class _AuroraBackgroundState extends State<AuroraBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 28),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (context.reduceMotion) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Stack(
      children: [
        Positioned.fill(
          child: RepaintBoundary(
            child: CustomPaint(painter: _AuroraPainter(_controller, colors)),
          ),
        ),
        // Its own layer: the grid is static, so it is recorded once instead
        // of with every aurora frame.
        Positioned.fill(
          child: RepaintBoundary(
            child: CustomPaint(painter: _DotGridPainter(colors)),
          ),
        ),
        widget.child,
      ],
    );
  }
}

class _AuroraPainter extends CustomPainter {
  _AuroraPainter(this.animation, this.colors) : super(repaint: animation);

  final Animation<double> animation;
  final ColorScheme colors;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(rect, Paint()..color = colors.surface);

    final isDark = colors.brightness == Brightness.dark;
    final t = animation.value * 2 * math.pi;
    final radius = math.max(size.width, size.height) * 0.55;

    // (colour, anchor x, anchor y, phase): three glows on slow Lissajous paths.
    final blobs = [
      (colors.primary, 0.15, 0.1, 0.0),
      (colors.tertiary, 0.85, 0.25, 2.1),
      (colors.secondary, 0.5, 0.95, 4.2),
    ];

    for (final (color, ax, ay, phase) in blobs) {
      final center = Offset(
        size.width * (ax + 0.12 * math.sin(t + phase)),
        size.height * (ay + 0.10 * math.cos(t * 2 + phase)),
      );
      final paint = Paint()
        ..shader = RadialGradient(
          colors: [
            color.withValues(alpha: isDark ? 0.20 : 0.13),
            color.withValues(alpha: 0),
          ],
        ).createShader(Rect.fromCircle(center: center, radius: radius));
      canvas.drawRect(rect, paint);
    }
  }

  @override
  bool shouldRepaint(_AuroraPainter oldDelegate) {
    return oldDelegate.colors != colors;
  }
}

class _DotGridPainter extends CustomPainter {
  _DotGridPainter(this.colors);

  final ColorScheme colors;

  static const double _gap = 28;

  @override
  void paint(Canvas canvas, Size size) {
    final points = <Offset>[
      for (var x = _gap / 2; x < size.width; x += _gap)
        for (var y = _gap / 2; y < size.height; y += _gap) Offset(x, y),
    ];
    canvas.drawPoints(
      PointMode.points,
      points,
      Paint()
        ..color = colors.onSurface.withValues(alpha: 0.06)
        ..strokeWidth = 1.6
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_DotGridPainter oldDelegate) {
    return oldDelegate.colors != colors;
  }
}
