import 'package:material_ui/material_ui.dart';

import '../../../../core/themes/app_spacing.dart';
import '../../../../core/themes/theme_extension.dart';
import '../../../../core/widgets/fx/motion.dart';
import '../../domain/models/technology.dart';
import 'technology_card.dart';

/// An endless, full-bleed strip of tech pills. Pauses under the pointer and
/// holds still under reduce motion.
///
/// Decorative repeat of the cards below, so it is hidden from semantics.
class TechMarquee extends StatefulWidget {
  const TechMarquee({
    required this.technologies,
    this.reverse = false,
    super.key,
  });

  final List<Technology> technologies;
  final bool reverse;

  @override
  State<TechMarquee> createState() => _TechMarqueeState();
}

class _TechMarqueeState extends State<TechMarquee>
    with SingleTickerProviderStateMixin {
  /// Copies of the set laid end to end; the strip shifts by one copy per loop
  /// so the seam never shows. ponytail: 3 copies cover a 1440px window while
  /// one set is ≥ 720px wide; add copies if the list ever gets much shorter.
  static const int _copies = 3;

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: Duration(seconds: 3 * widget.technologies.length.clamp(4, 40)),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _play();
  }

  void _play() {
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
    final surface = context.colors.surface;
    final strip = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var copy = 0; copy < _copies; copy++)
          for (final technology in widget.technologies)
            Padding(
              padding: const EdgeInsets.only(right: AppSpacing.sm),
              child: TechTile(technology: technology, compact: true),
            ),
      ],
    );

    return ExcludeSemantics(
      child: MouseRegion(
        onEnter: (_) => _controller.stop(),
        onExit: (_) => _play(),
        child: SizedBox(
          height: 52,
          child: ClipRect(
            child: DecoratedBox(
              // Edges melt into the page: a painted gradient, not a mask.
              position: DecorationPosition.foreground,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    surface,
                    surface.withValues(alpha: 0),
                    surface.withValues(alpha: 0),
                    surface,
                  ],
                  stops: const [0, 0.12, 0.88, 1],
                ),
              ),
              child: OverflowBox(
                maxWidth: double.infinity,
                alignment: Alignment.centerLeft,
                // Outer boundary keeps the scroll from repainting the page;
                // inner one records the chip strip once, then only moves it.
                child: RepaintBoundary(
                  child: AnimatedBuilder(
                    animation: _controller,
                    child: RepaintBoundary(child: strip),
                    builder: (context, child) {
                      final t = widget.reverse
                          ? 1 - _controller.value
                          : _controller.value;

                      return FractionalTranslation(
                        translation: Offset(-t / _copies, 0),
                        child: child,
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
