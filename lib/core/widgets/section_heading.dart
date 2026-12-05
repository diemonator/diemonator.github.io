import 'package:material_ui/material_ui.dart';

import '../themes/app_colors.dart';
import '../themes/app_spacing.dart';
import '../themes/theme_extension.dart';

/// The one section header used across the app: an eyebrow pill over a heavy
/// headline, underlined by a short brand-gradient bar.
class SectionHeading extends StatelessWidget {
  const SectionHeading({
    required this.title,
    this.eyebrow,
    this.alignment = CrossAxisAlignment.start,
    this.style,
    super.key,
  });

  final String title;
  final String? eyebrow;
  final CrossAxisAlignment alignment;

  /// Defaults to `headlineMedium`.
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final eyebrow = this.eyebrow;
    final colors = context.colors;

    return Column(
      crossAxisAlignment: alignment,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (eyebrow != null) ...[
          EyebrowPill(eyebrow),
          const SizedBox(height: AppSpacing.md),
        ],
        SelectableText(
          title,
          style: style ?? context.textTheme.headlineMedium,
          textAlign: alignment == CrossAxisAlignment.center
              ? TextAlign.center
              : TextAlign.start,
        ),
        const SizedBox(height: AppSpacing.md),
        Container(
          width: 64,
          height: 4,
          decoration: BoxDecoration(
            gradient: AppColors.brandGradient(colors),
            borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
          ),
        ),
      ],
    );
  }
}

/// Small tracked-out label in a tinted pill with a gradient dot.
class EyebrowPill extends StatelessWidget {
  const EyebrowPill(this.label, {super.key});

  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.primary.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
        border: Border.all(color: colors.primary.withValues(alpha: 0.25)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.xxs + 2,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: AppColors.brandGradient(colors),
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
            Text(
              label.toUpperCase(),
              style: context.textTheme.labelSmall?.copyWith(
                color: colors.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
