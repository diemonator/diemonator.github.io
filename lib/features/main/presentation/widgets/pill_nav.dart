import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/extensions/nav_items_extensions.dart';
import '../../../../core/navigation/app_routes.dart';
import '../../../../core/themes/app_colors.dart';
import '../../../../core/themes/app_spacing.dart';
import '../../../../core/themes/theme_extension.dart';
import '../../../../core/widgets/fx/motion.dart';

/// Floating glass pill holding the tab destinations. The selected tab swells
/// into a gradient capsule; [compact] shows labels only on the selected tab
/// so four tabs fit a narrow screen.
class PillNav extends StatelessWidget {
  const PillNav({
    required this.currentIndex,
    required this.onSelected,
    this.compact = false,
    this.expand = false,
    super.key,
  });

  final int currentIndex;
  final ValueChanged<int> onSelected;
  final bool compact;

  /// Stretch across the available width (the phone's bottom bar).
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final tabs = AppRoutes.tabs;

    return GlassPill(
      padding: const EdgeInsets.all(AppSpacing.xxs + 2),
      child: Row(
        mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          for (final (index, tab) in tabs.indexed)
            _PillNavItem(
              route: tab,
              selected: index == currentIndex,
              showLabel: !compact || index == currentIndex,
              onTap: () {
                if (index != currentIndex) {
                  HapticFeedback.selectionClick();
                  onSelected(index);
                }
              },
            ),
        ],
      ),
    );
  }
}

class _PillNavItem extends StatefulWidget {
  const _PillNavItem({
    required this.route,
    required this.selected,
    required this.showLabel,
    required this.onTap,
  });

  final AppRoutes route;
  final bool selected;
  final bool showLabel;
  final VoidCallback onTap;

  @override
  State<_PillNavItem> createState() => _PillNavItemState();
}

class _PillNavItemState extends State<_PillNavItem> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final selected = widget.selected;
    final label = context.getLocalizedNavItemLabel(widget.route);
    final foreground = selected
        ? colors.onPrimary
        : _hovered
        ? colors.onSurface
        : colors.onSurfaceVariant;

    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onTap,
          child: AnimatedContainer(
            duration: Motion.medium,
            curve: Motion.emphasized,
            padding: EdgeInsets.symmetric(
              horizontal: selected ? AppSpacing.md + 2 : AppSpacing.sm + 2,
              vertical: AppSpacing.sm,
            ),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
              gradient: selected ? AppColors.brandGradient(colors) : null,
              color: selected
                  ? null
                  : _hovered
                  ? colors.onSurface.withValues(alpha: 0.06)
                  : colors.onSurface.withValues(alpha: 0),
              boxShadow: [
                BoxShadow(
                  color: colors.primary.withValues(alpha: selected ? 0.4 : 0),
                  blurRadius: 18,
                  spreadRadius: -4,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedScale(
                  scale: selected ? 1.1 : 1,
                  duration: Motion.medium,
                  curve: Motion.spring,
                  child: Icon(
                    selected ? widget.route.activeIcon : widget.route.iconData,
                    size: 20,
                    color: foreground,
                  ),
                ),
                AnimatedSize(
                  duration: Motion.medium,
                  curve: Motion.emphasized,
                  child: widget.showLabel
                      ? Padding(
                          padding: const EdgeInsets.only(left: AppSpacing.xs),
                          child: AnimatedDefaultTextStyle(
                            duration: Motion.fast,
                            style: context.textTheme.labelLarge!.copyWith(
                              color: foreground,
                            ),
                            child: Text(label, maxLines: 1),
                          ),
                        )
                      : const SizedBox.shrink(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The translucent capsule all floating chrome sits in.
class GlassPill extends StatelessWidget {
  const GlassPill({
    required this.child,
    this.padding = const EdgeInsets.all(AppSpacing.xxs),
    super.key,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow.withValues(alpha: 0.86),
        borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
        border: Border.all(color: colors.outlineVariant),
        boxShadow: [
          BoxShadow(
            color: colors.shadow.withValues(alpha: 0.12),
            blurRadius: 24,
            spreadRadius: -8,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Padding(padding: padding, child: child),
    );
  }
}
