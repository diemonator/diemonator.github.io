import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Page transition: the incoming page grows out of [origin] inside an
/// expanding circle while settling upward. A path clip and a translate, so
/// the outgoing page never has to fade (no saveLayer).
class CircularRevealTransition extends AnimatedWidget {
  const CircularRevealTransition({
    required Animation<double> animation,
    required this.origin,
    required this.child,
    super.key,
  }) : super(listenable: animation);

  final Alignment origin;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final value = (listenable as Animation<double>).value;
    final t = Curves.easeInOutCubic.transform(value);
    if (t >= 1) {
      return child;
    }

    return ClipPath(
      clipper: _CircleClipper(t, origin),
      child: Transform.translate(offset: Offset(0, 28 * (1 - t)), child: child),
    );
  }
}

class _CircleClipper extends CustomClipper<Path> {
  const _CircleClipper(this.progress, this.origin);

  final double progress;
  final Alignment origin;

  @override
  Path getClip(Size size) {
    final center = origin.alongSize(size);
    // Distance to the farthest corner, so t = 1 covers the whole page.
    final reach = [
      Offset.zero,
      Offset(size.width, 0),
      Offset(0, size.height),
      Offset(size.width, size.height),
    ].map((corner) => (corner - center).distance).reduce(math.max);

    return Path()
      ..addOval(Rect.fromCircle(center: center, radius: reach * progress));
  }

  @override
  bool shouldReclip(_CircleClipper oldClipper) {
    return oldClipper.progress != progress || oldClipper.origin != origin;
  }
}
