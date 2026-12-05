import 'package:material_ui/material_ui.dart';

import '../../../../core/navigation/app_routes.dart';
import '../../../../core/themes/app_colors.dart';
import '../../../../core/themes/app_spacing.dart';
import '../../../../core/themes/theme_extension.dart';
import '../../../../core/widgets/fx/fancy_card.dart';
import '../../../../core/widgets/fx/gradient_text.dart';

/// A tilting glass tile: the category icon in a gradient-ringed badge up top,
/// its title and a giant gradient project count along the bottom.
class PortfolioCategoryCard extends StatelessWidget {
  const PortfolioCategoryCard({
    required this.category,
    required this.projectCount,
    required this.onTap,
    super.key,
  });

  final AppRoutes category;
  final int projectCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final count = projectCount > 0
        ? projectCount.toString().padLeft(2, '0')
        : '—';

    return FancyCard(
      onTap: onTap,
      semanticLabel: '${category.title}, $projectCount',
      child: Column(
        crossAxisAlignment: .stretch,
        children: [
          Row(
            children: [
              GradientRingBadge(icon: category.iconData),
              const Spacer(),
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  shape: .circle,
                  color: colors.primary.withValues(alpha: 0.1),
                  border: Border.all(
                    color: colors.primary.withValues(alpha: 0.25),
                  ),
                ),
                child: Icon(
                  Icons.arrow_outward_rounded,
                  size: 18,
                  color: colors.primary,
                ),
              ),
            ],
          ),
          const Spacer(),
          Row(
            crossAxisAlignment: .end,
            children: [
              Expanded(
                child: Text(
                  category.title,
                  maxLines: 1,
                  overflow: .ellipsis,
                  style: context.textTheme.titleLarge,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              GradientText(
                count,
                selectable: false,
                style: context.textTheme.displayMedium?.copyWith(height: 1),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Container(
            height: 3,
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

/// An icon on a glass disc inside a brand-gradient ring.
class GradientRingBadge extends StatelessWidget {
  const GradientRingBadge({required this.icon, this.size = 56, super.key});

  final IconData icon;
  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      width: size,
      height: size,
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        shape: .circle,
        gradient: AppColors.brandGradient(colors),
        boxShadow: [
          BoxShadow(
            color: colors.primary.withValues(alpha: 0.3),
            blurRadius: 18,
            spreadRadius: -6,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: .circle,
          color: colors.surfaceContainerLow,
        ),
        child: Icon(icon, size: size * 0.46, color: colors.primary),
      ),
    );
  }
}
