import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/themes/app_colors.dart';
import '../../../../core/themes/app_spacing.dart';
import '../../../../core/themes/theme_extension.dart';
import '../../../../core/widgets/fx/fancy_card.dart';
import '../../../../core/widgets/fx/motion.dart';
import '../../domain/models/technology.dart';

/// A titled glass panel of hoverable technology tiles.
class TechnologyCard extends StatelessWidget {
  const TechnologyCard({
    required this.title,
    required this.technologies,
    super.key,
  });

  final String title;
  final List<Technology> technologies;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return FancyCard(
      tilt: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 4,
                height: 22,
                decoration: BoxDecoration(
                  gradient: AppColors.brandGradient(
                    colors,
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                  borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(child: Text(title, style: context.textTheme.titleLarge)),
              Text(
                '${technologies.length}',
                style: context.textTheme.labelLarge?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              for (final technology in technologies)
                TechTile(technology: technology),
            ],
          ),
        ],
      ),
    );
  }
}

/// Icon + name tile. Lifts and lights its border on hover; pops on tap with
/// a selection tick.
class TechTile extends StatefulWidget {
  const TechTile({required this.technology, this.compact = false, super.key});

  final Technology technology;

  /// Smaller pill used by the marquee.
  final bool compact;

  @override
  State<TechTile> createState() => _TechTileState();
}

class _TechTileState extends State<TechTile> {
  bool _hovered = false;
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final compact = widget.compact;
    final iconSize = compact ? 18.0 : 26.0;
    final lift = _hovered && !context.reduceMotion ? -4.0 : 0.0;
    final scale = _pressed ? 0.94 : 1.0;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTapDown: (_) {
          HapticFeedback.selectionClick();
          setState(() => _pressed = true);
        },
        onTapUp: (_) => setState(() => _pressed = false),
        onTapCancel: () => setState(() => _pressed = false),
        child: AnimatedContainer(
          duration: Motion.fast,
          curve: Motion.emphasized,
          transform: Matrix4.translationValues(0, lift, 0)
            ..multiply(Matrix4.diagonal3Values(scale, scale, 1)),
          transformAlignment: Alignment.center,
          padding: EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: compact ? AppSpacing.xs : AppSpacing.sm,
          ),
          decoration: BoxDecoration(
            color: _hovered
                ? colors.primary.withValues(alpha: 0.12)
                : colors.surfaceContainerHigh.withValues(alpha: 0.55),
            borderRadius: BorderRadius.circular(
              compact ? AppSpacing.radiusPill : AppSpacing.radiusMd,
            ),
            border: Border.all(
              color: _hovered
                  ? colors.primary.withValues(alpha: 0.6)
                  : colors.outlineVariant,
            ),
            boxShadow: [
              BoxShadow(
                color: colors.primary.withValues(alpha: _hovered ? 0.25 : 0),
                blurRadius: 18,
                spreadRadius: -6,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Excluded from semantics: the label beside it names it.
              ExcludeSemantics(
                child: SvgPicture.asset(
                  widget.technology.svgPath,
                  height: iconSize,
                  width: iconSize,
                ),
              ),
              SizedBox(width: compact ? AppSpacing.xs : AppSpacing.sm),
              Text(
                widget.technology.title,
                style:
                    (compact
                            ? context.textTheme.labelLarge
                            : context.textTheme.titleSmall)
                        ?.copyWith(
                          color: _hovered ? colors.primary : colors.onSurface,
                        ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
