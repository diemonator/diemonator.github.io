import 'package:material_ui/material_ui.dart';

import 'motion.dart';

/// Wipes its child in (clip grows top → bottom while it rises into place) the
/// first time it scrolls into view. Clip + translate only: no fade, so no
/// saveLayer.
///
/// [delay] staggers siblings. It is folded into the animation itself rather
/// than a Timer, so nothing is left pending when the widget goes away.
class Reveal extends StatefulWidget {
  const Reveal({
    required this.child,
    this.delay = Duration.zero,
    this.offset = 36,
    super.key,
  });

  final Widget child;
  final Duration delay;

  /// How far below its resting place the child starts, in logical pixels.
  final double offset;

  @override
  State<Reveal> createState() => _RevealState();
}

class _RevealState extends State<Reveal> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(vsync: this);
  Animation<double> _progress = const AlwaysStoppedAnimation(0);
  ScrollPosition? _position;
  bool _triggered = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (context.reduceMotion) {
      _triggered = true;
      _progress = const AlwaysStoppedAnimation(1);
      _detach();
      return;
    }

    final position = Scrollable.maybeOf(context)?.position;
    if (position != _position) {
      _detach();
      _position = position?..addListener(_check);
    }
    WidgetsBinding.instance.addPostFrameCallback((_) => _check());
  }

  void _detach() {
    _position?.removeListener(_check);
    _position = null;
  }

  void _check() {
    if (_triggered || !mounted) {
      return;
    }
    final box = context.findRenderObject() as RenderBox?;
    if (box == null || !box.attached || !box.hasSize) {
      return;
    }

    final top = box.localToGlobal(Offset.zero).dy;
    if (top > MediaQuery.sizeOf(context).height * 0.94) {
      return;
    }

    _triggered = true;
    _detach();

    final total = widget.delay + Motion.slow;
    final start = widget.delay.inMicroseconds / total.inMicroseconds;
    _controller.duration = total;
    setState(() {
      _progress = CurvedAnimation(
        parent: _controller,
        curve: Interval(start, 1, curve: Motion.emphasized),
      );
    });
    _controller.forward();
  }

  @override
  void dispose() {
    _detach();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _progress,
      child: widget.child,
      builder: (context, child) {
        final t = _progress.value;
        // Fully shown: drop the clip so hover shadows and tilt aren't cut.
        if (t >= 1) {
          return child!;
        }

        return ClipRect(
          clipper: _WipeClipper(t),
          child: Transform.translate(
            offset: Offset(0, widget.offset * (1 - t)),
            child: child,
          ),
        );
      },
    );
  }
}

class _WipeClipper extends CustomClipper<Rect> {
  const _WipeClipper(this.progress);

  final double progress;

  /// Room around the child so its shadow is not shaved while revealing.
  static const double _bleed = 24;

  @override
  Rect getClip(Size size) {
    return Rect.fromLTWH(
      -_bleed,
      -_bleed,
      size.width + _bleed * 2,
      (size.height + _bleed * 2) * progress,
    );
  }

  @override
  bool shouldReclip(_WipeClipper oldClipper) {
    return oldClipper.progress != progress;
  }
}
