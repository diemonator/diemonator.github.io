import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/extensions/language_extensions.dart';
import '../../../../core/extensions/media_query_extensions.dart';
import '../../../../core/themes/app_colors.dart';
import '../../../../core/themes/app_spacing.dart';
import '../../../../core/themes/theme_extension.dart';
import '../../../../core/widgets/fx/motion.dart';
import '../../../../core/widgets/section_heading.dart';

/// Avatar in a spinning aurora ring beside a headline that rises in word by
/// word. Side by side on desktop, stacked and centred below that.
class HomeHero extends StatefulWidget {
  const HomeHero({super.key});

  @override
  State<HomeHero> createState() => _HomeHeroState();
}

class _HomeHeroState extends State<HomeHero>
    with SingleTickerProviderStateMixin {
  /// Drives the entrance: avatar pop, then the words, then the subline.
  late final AnimationController _intro = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (context.reduceMotion) {
      _intro.value = 1;
    } else if (_intro.isDismissed) {
      _intro.forward();
    }
  }

  @override
  void dispose() {
    _intro.dispose();
    super.dispose();
  }

  Animation<double> _interval(double begin, double end, [Curve? curve]) {
    return CurvedAnimation(
      parent: _intro,
      curve: Interval(begin, end, curve: curve ?? Motion.emphasized),
    );
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.appLocalizations;
    final isDesktop = context.isDesktopScreen;
    final isMobile = context.isMobileScreen;
    final align = isDesktop ? TextAlign.start : TextAlign.center;
    final cross = isDesktop
        ? CrossAxisAlignment.start
        : CrossAxisAlignment.center;

    final avatar = ScaleTransition(
      scale: _interval(0, 0.45, Motion.spring),
      child: _AvatarRing(size: isDesktop ? 280 : (isMobile ? 168 : 208)),
    );

    final text = Column(
      crossAxisAlignment: cross,
      mainAxisSize: MainAxisSize.min,
      children: [
        _Rise(animation: _interval(0.1, 0.4), child: EyebrowPill(lang.home)),
        const SizedBox(height: AppSpacing.md),
        _WordReveal(
          text: lang.personalStatement,
          animation: _interval(0.15, 0.85),
          style: context.textTheme.displayMedium,
          textAlign: align,
        ),
        const SizedBox(height: AppSpacing.lg),
        _Rise(
          animation: _interval(0.6, 1),
          child: ConstrainedBox(
            // A pull-quote reads best narrower than the column it sits in.
            constraints: const BoxConstraints(maxWidth: 560),
            child: SelectableText(
              lang.codingPhilosophy,
              style: context.textTheme.bodyLarge?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
              textAlign: align,
            ),
          ),
        ),
      ],
    );

    if (isDesktop) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxl),
        child: Row(
          children: [
            Expanded(child: text),
            const SizedBox(width: AppSpacing.xxl),
            avatar,
          ],
        ),
      );
    }

    return Padding(
      padding: EdgeInsets.symmetric(
        vertical: isMobile ? AppSpacing.md : AppSpacing.xl,
      ),
      child: Column(
        children: [
          avatar,
          const SizedBox(height: AppSpacing.xl),
          text,
        ],
      ),
    );
  }
}

/// Slides its child up out of a clip as [animation] runs.
class _Rise extends AnimatedWidget {
  const _Rise({required Animation<double> animation, required this.child})
    : super(listenable: animation);

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final t = (listenable as Animation<double>).value;
    if (t >= 1) {
      return child;
    }

    return ClipRect(
      child: FractionalTranslation(translation: Offset(0, 1 - t), child: child),
    );
  }
}

/// The statement as one masked word per box, each rising a beat after the
/// last. The closing words take the brand gradient. A [SelectionArea] keeps
/// the sentence selectable as a whole; each word carries its trailing space
/// so a copy reads naturally.
class _WordReveal extends StatelessWidget {
  const _WordReveal({
    required this.text,
    required this.animation,
    required this.style,
    required this.textAlign,
  });

  final String text;
  final Animation<double> animation;
  final TextStyle? style;
  final TextAlign textAlign;

  /// How many trailing words carry the gradient.
  static const int _highlighted = 3;

  @override
  Widget build(BuildContext context) {
    final words = text.split(' ');
    final colors = context.colors;
    final base = DefaultTextStyle.of(context).style.merge(style);
    final fontSize = base.fontSize ?? 36;
    final gradient = Paint()
      ..shader = LinearGradient(
        colors: AppColors.brand(colors),
        tileMode: TileMode.mirror,
      ).createShader(Rect.fromLTWH(0, 0, fontSize * 6, fontSize));
    // A style cannot carry both a colour and a foreground paint.
    final gradientStyle = TextStyle(
      fontSize: base.fontSize,
      fontWeight: base.fontWeight,
      fontFamily: base.fontFamily,
      fontFamilyFallback: base.fontFamilyFallback,
      height: base.height,
      letterSpacing: base.letterSpacing,
      foreground: gradient,
    );
    final highlightFrom = words.length - _highlighted;
    final step = 1 / (words.length + 3);

    return SelectionArea(
      child: Wrap(
        alignment: textAlign == TextAlign.center
            ? WrapAlignment.center
            : WrapAlignment.start,
        children: [
          for (var i = 0; i < words.length; i++)
            _Rise(
              animation: CurvedAnimation(
                parent: animation,
                curve: Interval(
                  i * step,
                  math.min(1, (i + 4) * step),
                  curve: Motion.emphasized,
                ),
              ),
              child: Text(
                i == words.length - 1 ? words[i] : '${words[i]} ',
                style: i >= highlightFrom ? gradientStyle : base,
              ),
            ),
        ],
      ),
    );
  }
}

/// The photo inside a slowly turning sweep-gradient ring with a soft glow.
class _AvatarRing extends StatefulWidget {
  const _AvatarRing({required this.size});

  final double size;

  @override
  State<_AvatarRing> createState() => _AvatarRingState();
}

class _AvatarRingState extends State<_AvatarRing>
    with SingleTickerProviderStateMixin {
  late final AnimationController _spin = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 9),
  );
  bool _pressed = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (context.reduceMotion) {
      _spin.stop();
    } else if (!_spin.isAnimating) {
      _spin.repeat();
    }
  }

  @override
  void dispose() {
    _spin.dispose();
    super.dispose();
  }

  void _setPressed(bool pressed) => setState(() => _pressed = pressed);

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final size = widget.size;
    final ring = size * 0.035;

    return GestureDetector(
      onTapDown: (_) {
        HapticFeedback.selectionClick();
        _setPressed(true);
      },
      onTapUp: (_) => _setPressed(false),
      onTapCancel: () => _setPressed(false),
      child: AnimatedScale(
        scale: _pressed ? 0.95 : 1,
        duration: Motion.fast,
        curve: Motion.spring,
        child: SizedBox.square(
          dimension: size,
          child: RepaintBoundary(
            child: CustomPaint(
              painter: _RingPainter(_spin, colors, ring),
              child: Padding(
                padding: EdgeInsets.all(ring * 2.2),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: colors.surfaceContainer,
                    image: const DecorationImage(
                      image: AssetImage(AppAssets.me),
                      fit: BoxFit.cover,
                    ),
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

class _RingPainter extends CustomPainter {
  _RingPainter(this.animation, this.colors, this.stroke)
    : super(repaint: animation);

  final Animation<double> animation;
  final ColorScheme colors;
  final double stroke;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.shortestSide / 2 - stroke;
    final rect = Rect.fromCircle(center: center, radius: radius);
    final brand = AppColors.brand(colors);
    final sweep = SweepGradient(
      colors: [...brand, brand.first],
      transform: GradientRotation(animation.value * 2 * math.pi),
    ).createShader(rect);

    // Glow: a wide, blurred stroke of the same sweep under the crisp ring.
    canvas
      ..drawCircle(
        center,
        radius,
        Paint()
          ..shader = sweep
          ..style = PaintingStyle.stroke
          ..strokeWidth = stroke * 3
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, stroke * 3)
          ..color = Colors.white.withValues(alpha: 0.5),
      )
      ..drawCircle(
        center,
        radius,
        Paint()
          ..shader = sweep
          ..style = PaintingStyle.stroke
          ..strokeWidth = stroke,
      );
  }

  @override
  bool shouldRepaint(_RingPainter oldDelegate) {
    return oldDelegate.colors != colors || oldDelegate.stroke != stroke;
  }
}
