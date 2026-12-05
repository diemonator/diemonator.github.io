import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../themes/app_colors.dart';
import '../../themes/app_spacing.dart';
import 'motion.dart';

/// The app's interactive surface: translucent glass panel that tilts toward
/// the pointer, follows it with a soft spotlight, lights its border on hover,
/// presses in on tap and answers with a haptic tick.
///
/// All effects are transforms, shadows and shader paints: no saveLayer.
class FancyCard extends StatefulWidget {
  const FancyCard({
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(AppSpacing.lg),
    this.borderRadius = AppSpacing.radiusXl,
    this.tilt = true,
    this.semanticLabel,
    super.key,
  });

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final double borderRadius;

  /// Large cards read better without tilt; it is meant for tiles.
  final bool tilt;
  final String? semanticLabel;

  @override
  State<FancyCard> createState() => _FancyCardState();
}

class _FancyCardState extends State<FancyCard> {
  Offset? _pointer;

  /// Captured on hover: the tilt needs the card's size, which can't be read
  /// during build.
  Size? _size;
  bool _pressed = false;
  bool _focused = false;

  bool get _hovered => _pointer != null;

  void _onHover(PointerEvent event) {
    final box = context.findRenderObject() as RenderBox?;
    setState(() {
      _pointer = event.localPosition;
      _size = box != null && box.hasSize ? box.size : null;
    });
  }

  void _activate() {
    final onTap = widget.onTap;
    if (onTap == null) {
      return;
    }
    HapticFeedback.lightImpact();
    onTap();
  }

  Matrix4 _transform(Size? size) {
    final scale = _pressed
        ? 0.97
        : _hovered || _focused
        ? 1.012
        : 1.0;
    final matrix = Matrix4.identity()..setEntry(3, 2, 0.0011);

    final pointer = _pointer;
    if (widget.tilt &&
        pointer != null &&
        size != null &&
        !context.reduceMotion) {
      final dx = (pointer.dx / size.width - 0.5).clamp(-0.5, 0.5);
      final dy = (pointer.dy / size.height - 0.5).clamp(-0.5, 0.5);
      matrix
        ..rotateX(-dy * 0.14)
        ..rotateY(dx * 0.14);
    }

    return matrix..multiply(Matrix4.diagonal3Values(scale, scale, 1));
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final interactive = widget.onTap != null;
    final lit = _hovered || _focused;
    final radius = BorderRadius.circular(widget.borderRadius);

    final panel = AnimatedContainer(
      duration: Motion.fast,
      curve: Curves.easeOut,
      transform: _transform(_size),
      transformAlignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.glass(colors),
        borderRadius: radius,
        border: Border.all(
          color: lit
              ? colors.primary.withValues(alpha: 0.55)
              : colors.outlineVariant,
        ),
        boxShadow: [
          BoxShadow(
            color: lit
                ? colors.primary.withValues(alpha: 0.22)
                : colors.shadow.withValues(alpha: 0.06),
            blurRadius: lit ? 36 : 16,
            spreadRadius: lit ? -4 : -6,
            offset: Offset(0, lit ? 18 : 8),
          ),
        ],
      ),
      child: CustomPaint(
        painter: _SpotlightPainter(
          pointer: _pointer,
          radius: widget.borderRadius,
          colors: colors,
        ),
        child: Padding(padding: widget.padding, child: widget.child),
      ),
    );

    if (!interactive) {
      return MouseRegion(
        onHover: _onHover,
        onExit: (_) => setState(() => _pointer = null),
        child: panel,
      );
    }

    return Semantics(
      button: true,
      label: widget.semanticLabel,
      child: FocusableActionDetector(
        mouseCursor: SystemMouseCursors.click,
        onShowFocusHighlight: (focused) => setState(() => _focused = focused),
        onShowHoverHighlight: (hovered) {
          if (!hovered) {
            setState(() => _pointer = null);
          }
        },
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              _activate();
              return null;
            },
          ),
        },
        child: MouseRegion(
          onHover: _onHover,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapDown: (_) => setState(() => _pressed = true),
            onTapUp: (_) => setState(() => _pressed = false),
            onTapCancel: () => setState(() => _pressed = false),
            onTap: _activate,
            child: panel,
          ),
        ),
      ),
    );
  }
}

/// A radial glow under the pointer, clipped to the card's rounded rect with a
/// canvas clip (not a clip layer).
class _SpotlightPainter extends CustomPainter {
  const _SpotlightPainter({
    required this.pointer,
    required this.radius,
    required this.colors,
  });

  final Offset? pointer;
  final double radius;
  final ColorScheme colors;

  @override
  void paint(Canvas canvas, Size size) {
    final pointer = this.pointer;
    if (pointer == null) {
      return;
    }

    final rect = Offset.zero & size;
    final glow = size.shortestSide * 0.9;
    canvas
      ..save()
      ..clipRRect(RRect.fromRectAndRadius(rect, Radius.circular(radius)))
      ..drawRect(
        rect,
        Paint()
          ..shader = RadialGradient(
            colors: [
              colors.primary.withValues(alpha: 0.16),
              colors.tertiary.withValues(alpha: 0.06),
              colors.primary.withValues(alpha: 0),
            ],
            stops: const [0, 0.45, 1],
          ).createShader(Rect.fromCircle(center: pointer, radius: glow)),
      )
      ..restore();
  }

  @override
  bool shouldRepaint(_SpotlightPainter oldDelegate) {
    return oldDelegate.pointer != pointer || oldDelegate.colors != colors;
  }
}
