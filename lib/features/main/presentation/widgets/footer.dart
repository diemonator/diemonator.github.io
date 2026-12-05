import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/extensions/language_extensions.dart';
import '../../../../core/themes/app_colors.dart';
import '../../../../core/themes/app_spacing.dart';
import '../../../../core/themes/theme_extension.dart';

/// Sign-off at the end of every page's scroll content: a gradient hairline,
/// the signature and the copyright line.
class Footer extends StatelessWidget {
  const Footer({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.xxl),
      child: Column(
        mainAxisSize: .min,
        children: [
          Container(
            height: 1,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  colors.primary.withValues(alpha: 0),
                  ...AppColors.brand(colors),
                  colors.secondary.withValues(alpha: 0),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          SvgPicture.asset(
            AppAssets.signature,
            height: 28,
            colorFilter: ColorFilter.mode(
              colors.onSurfaceVariant,
              BlendMode.srcIn,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          SelectableText(
            context.appLocalizations.footer,
            textAlign: TextAlign.center,
            style: context.textTheme.bodySmall?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
