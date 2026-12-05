import 'dart:math' as math;

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/extensions/language_extensions.dart';
import '../../../core/extensions/media_query_extensions.dart';
import '../../../core/themes/app_colors.dart';
import '../../../core/themes/app_spacing.dart';
import '../../../core/themes/theme_extension.dart';
import '../../../core/widgets/fx/fancy_card.dart';
import '../../../core/widgets/fx/gradient_text.dart';
import '../../../core/widgets/fx/motion.dart';
import '../../../core/widgets/fx/reveal.dart';
import '../../main/presentation/widgets/footer.dart';
import 'bloc/home_bloc.dart';
import 'bloc/home_state.dart';
import 'widgets/home_hero.dart';
import 'widgets/parallax_cover.dart';
import 'widgets/tech_marquee.dart';
import 'widgets/technology_card.dart';

class HomeView extends StatelessWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    final page = context.pagePadding;
    final content = context.contentPadding;

    return BlocBuilder<HomeBloc, HomeState>(
      builder: (context, state) {
        return ListView(
          // Full-bleed band in the middle, so only the vertical page padding
          // goes on the list; text blocks take the side gutters themselves.
          padding: EdgeInsets.only(top: page.top, bottom: page.bottom),
          children: [
            Padding(padding: content, child: const HomeHero()),
            Reveal(child: _ShowcaseBand(state: state)),
            Padding(
              padding: content.copyWith(top: AppSpacing.xxl),
              child: _Details(state: state),
            ),
            Padding(padding: content, child: const Footer()),
          ],
        );
      },
    );
  }
}

/// Full-bleed gradient band: the floating devices illustration over two
/// tech marquees running in opposite directions.
class _ShowcaseBand extends StatelessWidget {
  const _ShowcaseBand({required this.state});

  final HomeState state;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isMobile = context.isMobileScreen;
    final hairline = BorderSide(color: colors.primary.withValues(alpha: 0.2));

    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            colors.primary.withValues(alpha: 0.14),
            colors.tertiary.withValues(alpha: 0.08),
            colors.secondary.withValues(alpha: 0.14),
          ],
        ),
        border: Border(top: hairline, bottom: hairline),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          vertical: isMobile ? AppSpacing.xl : AppSpacing.xxl,
        ),
        child: Column(
          children: [
            Padding(
              padding: context.contentPadding,
              child: _FloatingIllustration(
                width: math.min(
                  context.contentWidth * (isMobile ? 0.9 : 0.6),
                  720,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            TechMarquee(technologies: state.technologies),
            const SizedBox(height: AppSpacing.sm),
            TechMarquee(
              technologies: state.programmingLanguages,
              reverse: true,
            ),
          ],
        ),
      ),
    );
  }
}

/// The illustration bobbing gently on a slow sine; still under reduce motion.
class _FloatingIllustration extends StatefulWidget {
  const _FloatingIllustration({required this.width});

  final double width;

  @override
  State<_FloatingIllustration> createState() => _FloatingIllustrationState();
}

class _FloatingIllustrationState extends State<_FloatingIllustration>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 6),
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
    // Outer boundary: the bob repaints only this layer, not the page around
    // it. Inner one: the SVG is recorded once and then only moved.
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _controller,
        child: RepaintBoundary(
          child: SvgPicture.asset(AppAssets.homeCover, width: widget.width),
        ),
        builder: (context, child) {
          final dy = math.sin(_controller.value * 2 * math.pi) * 8;

          return Transform.translate(offset: Offset(0, dy), child: child);
        },
      ),
    );
  }
}

/// Intro card, the two tech panels and the parallax cover photo. Two columns
/// on desktop, one stack below that.
class _Details extends StatelessWidget {
  const _Details({required this.state});

  final HomeState state;

  @override
  Widget build(BuildContext context) {
    final lang = context.appLocalizations;
    const gap = SizedBox(height: AppSpacing.lg);

    final intro = Reveal(child: _IntroCard(text: lang.smallIntro));
    const cover = Reveal(
      delay: Duration(milliseconds: 150),
      child: ParallaxCover(),
    );
    final tech = Reveal(
      delay: const Duration(milliseconds: 100),
      child: TechnologyCard(
        title: lang.techStack,
        technologies: state.technologies,
      ),
    );
    final languages = Reveal(
      delay: const Duration(milliseconds: 200),
      child: TechnologyCard(
        title: lang.programmingLanguageStack,
        technologies: state.programmingLanguages,
      ),
    );

    if (!context.isDesktopScreen) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [intro, gap, tech, gap, languages, gap, cover],
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [intro, gap, cover],
          ),
        ),
        const SizedBox(width: AppSpacing.lg),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [tech, gap, languages],
          ),
        ),
      ],
    );
  }
}

/// The intro in a glass card: the first line (the greeting and name) in the
/// brand gradient, the rest plain, under a large gradient quote mark.
class _IntroCard extends StatelessWidget {
  const _IntroCard({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final lines = text.split('\n');
    final style = context.textTheme.headlineSmall;
    final rest = lines.skip(1).join('\n');

    return FancyCard(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ExcludeSemantics(
            child: Text(
              '“',
              style: TextStyle(
                fontSize: 72,
                height: 0.8,
                fontWeight: FontWeight.w900,
                foreground: Paint()
                  ..shader = AppColors.brandGradient(colors)
                      .createShader(const Rect.fromLTWH(0, 0, 40, 60)),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          GradientText(lines.first, style: style),
          if (rest.isNotEmpty)
            SelectableText(
              rest,
              style: style?.copyWith(color: colors.onSurface),
            ),
          const SizedBox(height: AppSpacing.lg),
          Container(
            width: 64,
            height: 4,
            decoration: BoxDecoration(
              gradient: AppColors.brandGradient(colors),
              borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
            ),
          ),
        ],
      ),
    );
  }
}
