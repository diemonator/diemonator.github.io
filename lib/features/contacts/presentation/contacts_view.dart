import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/extensions/language_extensions.dart';
import '../../../core/extensions/media_query_extensions.dart';
import '../../../core/themes/app_colors.dart';
import '../../../core/themes/app_spacing.dart';
import '../../../core/themes/theme_extension.dart';
import '../../../core/widgets/fx/fancy_card.dart';
import '../../../core/widgets/fx/gradient_text.dart';
import '../../../core/widgets/fx/motion.dart';
import '../../../core/widgets/fx/reveal.dart';
import '../../../core/widgets/section_heading.dart';
import '../../main/presentation/widgets/footer.dart';
import '../domain/models/contact_method.dart';
import '../domain/models/social_link.dart';
import 'bloc/contacts_bloc.dart';
import 'bloc/contacts_event.dart';
import 'bloc/contacts_state.dart';

class ContactsView extends StatelessWidget {
  const ContactsView({super.key});

  @override
  Widget build(BuildContext context) {
    final isTabletSized = context.isTabletSizedScreen;

    return SingleChildScrollView(
      padding: context.pagePadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (isTabletSized)
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _Title(),
                SizedBox(height: AppSpacing.xxl),
                _Details(),
              ],
            )
          else
            const Padding(
              padding: EdgeInsets.only(top: AppSpacing.xxl),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: _Title()),
                  SizedBox(width: AppSpacing.xxxl),
                  Expanded(child: _Details()),
                ],
              ),
            ),
          const Footer(),
        ],
      ),
    );
  }
}

class _Title extends StatelessWidget {
  const _Title();

  @override
  Widget build(BuildContext context) {
    final lang = context.appLocalizations;

    return Stack(
      children: [
        const Positioned.fill(child: _Orb()),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Reveal(child: EyebrowPill(lang.contacts)),
            const SizedBox(height: AppSpacing.md),
            Reveal(
              delay: const Duration(milliseconds: 80),
              child: GradientText(
                lang.getInTouch,
                style: context.textTheme.displayLarge,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Reveal(
              delay: const Duration(milliseconds: 160),
              child: SelectableText(
                lang.sayHello,
                style: context.textTheme.bodyLarge?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Two soft brand-coloured glows drifting behind the headline. Painted
/// radial gradients on a ticker; holds still under reduce-motion.
class _Orb extends StatefulWidget {
  const _Orb();

  @override
  State<_Orb> createState() => _OrbState();
}

class _OrbState extends State<_Orb> with TickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 14),
  );

  /// Grows the glows from nothing once the page has settled.
  late final AnimationController _bloom = AnimationController(
    vsync: this,
    duration: Motion.slow,
  );

  Animation<double>? _route;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (context.reduceMotion) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }

    // The orb's first raster is costly on web (~8 ms). Painted during the
    // page transition it pushed that frame past 16 ms, so it waits for the
    // transition to finish and lands in an otherwise idle frame instead.
    final route = ModalRoute.of(context)?.animation;
    if (route != _route) {
      _route?.removeStatusListener(_onRouteStatus);
      _route = route?..addStatusListener(_onRouteStatus);
    }
    if (route == null || route.isCompleted) {
      _startBloom();
    }
  }

  void _onRouteStatus(AnimationStatus status) {
    if (status.isCompleted) {
      _startBloom();
    }
  }

  void _startBloom() {
    if (_bloom.isAnimating || _bloom.isCompleted) {
      return;
    }
    if (context.reduceMotion) {
      _bloom.value = 1;
    } else {
      _bloom.forward();
    }
  }

  @override
  void dispose() {
    _route?.removeStatusListener(_onRouteStatus);
    _controller.dispose();
    _bloom.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // The page is a SingleChildScrollView, which adds no repaint boundaries
    // of its own: without this one, every orb frame repainted all of Contacts.
    return IgnorePointer(
      child: RepaintBoundary(
        child: CustomPaint(
          painter: _OrbPainter(
            animation: _controller,
            bloom: CurvedAnimation(parent: _bloom, curve: Motion.emphasized),
            colors: context.colors,
          ),
        ),
      ),
    );
  }
}

class _OrbPainter extends CustomPainter {
  _OrbPainter({
    required this.animation,
    required this.bloom,
    required this.colors,
  }) : super(repaint: Listenable.merge([animation, bloom]));

  final Animation<double> animation;

  /// 0 → 1 as the glows grow in; nothing is drawn at 0.
  final Animation<double> bloom;
  final ColorScheme colors;

  @override
  void paint(Canvas canvas, Size size) {
    if (bloom.value == 0) {
      return;
    }
    final a = animation.value * 2 * math.pi;
    final r = math.min(size.shortestSide, 320.0) * bloom.value;
    final strength = colors.brightness == Brightness.dark ? 0.32 : 0.2;

    // drawRect over the circle's bounds, not drawCircle: the gradient fades
    // to transparent at the radius, so it looks the same, but it reuses the
    // radial-gradient-rect shader the aurora already compiled. drawCircle
    // needed its own, costing a ~10 ms frame the first time Contacts opened
    // on web.
    void glow(Offset center, Color color, double radius) {
      canvas.drawRect(
        Rect.fromCircle(center: center, radius: radius),
        Paint()
          ..shader = RadialGradient(
            colors: [
              color.withValues(alpha: strength),
              color.withValues(alpha: 0),
            ],
          ).createShader(Rect.fromCircle(center: center, radius: radius)),
      );
    }

    glow(
      Offset(
        size.width * 0.3 + math.cos(a) * r * 0.25,
        size.height * 0.45 + math.sin(a) * r * 0.15,
      ),
      colors.primary,
      r * 0.9,
    );
    glow(
      Offset(
        size.width * 0.6 + math.cos(a + math.pi) * r * 0.2,
        size.height * 0.4 + math.sin(a * 2) * r * 0.12,
      ),
      colors.tertiary,
      r * 0.7,
    );
  }

  @override
  bool shouldRepaint(_OrbPainter oldDelegate) {
    return oldDelegate.colors != colors || oldDelegate.animation != animation;
  }
}

class _Details extends StatelessWidget {
  const _Details();

  @override
  Widget build(BuildContext context) {
    final lang = context.appLocalizations;
    final bloc = context.read<ContactsBloc>();

    return BlocBuilder<ContactsBloc, ContactsState>(
      builder: (context, state) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final (index, method) in state.methods.indexed)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: Reveal(
                  delay: Duration(milliseconds: 80 * index),
                  child: _ContactRow(
                    method: method,
                    onTap: () => bloc.add(ContactsOpenMethodEvent(method)),
                  ),
                ),
              ),
            const SizedBox(height: AppSpacing.xl),
            Reveal(child: EyebrowPill(lang.follow)),
            const SizedBox(height: AppSpacing.md),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                for (final (index, link) in state.links.indexed)
                  Reveal(
                    delay: Duration(milliseconds: 60 * index),
                    offset: 20,
                    child: _SocialButton(
                      link: link,
                      onTap: () => bloc.add(ContactsOpenLinkEvent(link)),
                    ),
                  ),
              ],
            ),
          ],
        );
      },
    );
  }
}

/// A glass card per contact method. Tappable ones get an arrow that slides
/// out toward the corner on hover; plain facts (the address) stay static and
/// selectable.
class _ContactRow extends StatefulWidget {
  const _ContactRow({required this.method, required this.onTap});

  final ContactMethod method;
  final VoidCallback onTap;

  @override
  State<_ContactRow> createState() => _ContactRowState();
}

class _ContactRowState extends State<_ContactRow> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final method = widget.method;
    final label = method.label;
    final text = label != null ? label(context.appLocalizations) : method.value;
    final isTappable = method.action != ContactAction.none;
    final colors = context.colors;
    final style = context.textTheme.bodyLarge?.copyWith(
      color: isTappable ? colors.onSurface : colors.onSurfaceVariant,
      fontWeight: isTappable ? FontWeight.w600 : null,
    );
    final duration = context.reduceMotion ? Duration.zero : Motion.fast;

    final row = Row(
      children: [
        AnimatedContainer(
          duration: duration,
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
            gradient: _hovered ? AppColors.brandGradient(colors) : null,
            color: _hovered ? null : colors.primary.withValues(alpha: 0.12),
          ),
          child: Icon(
            method.icon,
            size: 20,
            color: _hovered ? colors.onPrimary : colors.primary,
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: isTappable
              ? Text(text, style: style)
              : SelectableText(text, style: style),
        ),
        if (isTappable) ...[
          const SizedBox(width: AppSpacing.sm),
          AnimatedSlide(
            offset: _hovered ? const Offset(0.25, -0.25) : Offset.zero,
            duration: duration,
            curve: Motion.spring,
            child: AnimatedScale(
              scale: _hovered ? 1.15 : 1,
              duration: duration,
              child: Icon(
                Icons.arrow_outward_rounded,
                size: 20,
                color: _hovered ? colors.tertiary : colors.primary,
              ),
            ),
          ),
        ],
      ],
    );

    final card = FancyCard(
      tilt: false,
      onTap: isTappable ? widget.onTap : null,
      semanticLabel: isTappable ? text : null,
      borderRadius: AppSpacing.radiusLg,
      padding: const EdgeInsets.all(AppSpacing.sm),
      child: row,
    );

    if (!isTappable) {
      return card;
    }
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: card,
    );
  }
}

/// Round glass tile that lifts and tilts a little on hover, ticks a haptic
/// on press and opens the link.
class _SocialButton extends StatefulWidget {
  const _SocialButton({required this.link, required this.onTap});

  final SocialLink link;
  final VoidCallback onTap;

  @override
  State<_SocialButton> createState() => _SocialButtonState();
}

class _SocialButtonState extends State<_SocialButton> {
  static const double _size = 56;

  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final duration = context.reduceMotion ? Duration.zero : Motion.medium;

    // The asset name is the only thing identifying the network, so the url
    // doubles as the accessible label.
    return Tooltip(
      message: widget.link.url,
      child: AnimatedSlide(
        offset: _hovered ? const Offset(0, -0.12) : Offset.zero,
        duration: duration,
        curve: Motion.spring,
        child: AnimatedRotation(
          turns: _hovered ? -0.03 : 0,
          duration: duration,
          curve: Motion.spring,
          child: AnimatedContainer(
            duration: duration,
            width: _size,
            height: _size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.glass(colors),
              border: Border.all(
                color: _hovered
                    ? colors.primary.withValues(alpha: 0.6)
                    : colors.outlineVariant,
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: _hovered
                      ? colors.primary.withValues(alpha: 0.35)
                      : colors.shadow.withValues(alpha: 0.08),
                  blurRadius: _hovered ? 28 : 12,
                  spreadRadius: -4,
                  offset: Offset(0, _hovered ? 12 : 6),
                ),
              ],
            ),
            child: Material(
              type: MaterialType.transparency,
              shape: const CircleBorder(),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                customBorder: const CircleBorder(),
                onHover: (hovered) => setState(() => _hovered = hovered),
                onTap: () {
                  HapticFeedback.lightImpact();
                  widget.onTap();
                },
                child: Center(
                  child: SvgPicture.asset(
                    widget.link.svgPath,
                    height: 24,
                    width: 24,
                    colorFilter: ColorFilter.mode(
                      colors.onSurface,
                      BlendMode.srcIn,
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
