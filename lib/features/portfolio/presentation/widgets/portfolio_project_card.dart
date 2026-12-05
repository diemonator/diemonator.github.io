import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/extensions/language_extensions.dart';
import '../../../../core/extensions/media_query_extensions.dart';
import '../../../../core/themes/app_colors.dart';
import '../../../../core/themes/app_spacing.dart';
import '../../../../core/themes/theme_extension.dart';
import '../../../../core/widgets/fx/fancy_card.dart';
import '../../../../core/widgets/fx/gradient_text.dart';
import '../../../../core/widgets/fx/motion.dart';
import '../../domain/models/portfolio_project.dart';
import 'project_description.dart';

/// One project: a gradient "01" index and language chip over the title, then
/// the description beside (or under) the artwork, which floats gently on a
/// soft gradient panel.
class PortfolioProjectCard extends StatelessWidget {
  const PortfolioProjectCard({
    required this.project,
    this.index = 0,
    super.key,
  });

  final PortfolioProject project;

  /// Zero-based position on the page, shown as "01", "02"…
  final int index;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    // Stacking beats side-by-side below the tablet break: the artwork would
    // otherwise squeeze the description into a column a few words wide.
    final isStacked = context.isTabletSizedScreen;

    final artwork = _ArtworkPanel(
      svg: project.svgImage,
      height: isStacked ? 150 : 210,
      phase: index * 0.37,
    );

    final body = Column(
      crossAxisAlignment: .start,
      children: [
        SelectableText(project.title, style: context.textTheme.headlineSmall),
        const SizedBox(height: AppSpacing.sm),
        Container(
          width: 48,
          height: 3,
          decoration: BoxDecoration(
            gradient: AppColors.brandGradient(colors),
            borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        ProjectDescription(project.description),
        if (project.gitHubLink case final link?) ...[
          const SizedBox(height: AppSpacing.md),
          _ViewCodeButton(link),
        ],
      ],
    );

    return FancyCard(
      tilt: false,
      padding: EdgeInsets.all(isStacked ? AppSpacing.lg : AppSpacing.xl),
      child: Column(
        crossAxisAlignment: .stretch,
        children: [
          Row(
            children: [
              GradientText(
                (index + 1).toString().padLeft(2, '0'),
                selectable: false,
                style: context.textTheme.headlineLarge?.copyWith(height: 1),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Container(
                  height: 1,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        colors.primary.withValues(alpha: 0.5),
                        colors.primary.withValues(alpha: 0),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              _LanguageChip(svg: project.svgLanguage),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          if (isStacked) ...[
            artwork,
            const SizedBox(height: AppSpacing.lg),
            body,
          ] else
            Row(
              crossAxisAlignment: .start,
              children: [
                Expanded(flex: 3, child: body),
                const SizedBox(width: AppSpacing.xl),
                Expanded(flex: 2, child: artwork),
              ],
            ),
        ],
      ),
    );
  }
}

class _LanguageChip extends StatelessWidget {
  const _LanguageChip({required this.svg});

  final String svg;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.xs),
      decoration: BoxDecoration(
        color: colors.surfaceContainerHigh.withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        border: Border.all(color: colors.primary.withValues(alpha: 0.25)),
      ),
      child: SvgPicture.asset(svg, height: 26, width: 26),
    );
  }
}

/// The artwork on a soft brand-tinted panel, bobbing a few pixels up and down.
/// Translate only; holds still under reduce motion.
class _ArtworkPanel extends StatefulWidget {
  const _ArtworkPanel({
    required this.svg,
    required this.height,
    required this.phase,
  });

  final String svg;
  final double height;

  /// Start offset in the loop (0–1) so neighbouring cards don't bob in sync.
  final double phase;

  @override
  State<_ArtworkPanel> createState() => _ArtworkPanelState();
}

class _ArtworkPanelState extends State<_ArtworkPanel>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 4),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (context.reduceMotion) {
      _controller
        ..stop()
        ..value = 0;
    } else if (!_controller.isAnimating) {
      _controller
        ..value = widget.phase % 1
        ..repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: colors.primary.withValues(alpha: 0.15)),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            colors.primary.withValues(alpha: 0.14),
            colors.tertiary.withValues(alpha: 0.08),
            colors.secondary.withValues(alpha: 0.12),
          ],
        ),
      ),
      // Outer boundary: the float repaints only this layer, not the card.
      // Inner one: the artwork is recorded once and then only moved.
      child: RepaintBoundary(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            final t = _controller.value * 2 * math.pi;

            return Transform.translate(
              offset: Offset(0, math.sin(t) * 6),
              child: Transform.rotate(
                angle: math.sin(t + 1) * 0.012,
                child: child,
              ),
            );
          },
          child: RepaintBoundary(
            child: SvgPicture.asset(widget.svg, height: widget.height),
          ),
        ),
      ),
    );
  }
}

/// Opens the project's repository in the browser.
class _ViewCodeButton extends StatelessWidget {
  const _ViewCodeButton(this.url);

  final String url;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: OutlinedButton.icon(
        onPressed: () {
          HapticFeedback.lightImpact();
          launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
        },
        icon: SvgPicture.asset(
          AppAssets.github,
          width: 18,
          height: 18,
          colorFilter: ColorFilter.mode(
            context.colors.onSurface,
            BlendMode.srcIn,
          ),
        ),
        label: Text(context.appLocalizations.viewCode),
        style: OutlinedButton.styleFrom(
          foregroundColor: context.colors.onSurface,
          side: BorderSide(color: context.colors.outline),
          shape: const StadiumBorder(),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
        ),
      ),
    );
  }
}
