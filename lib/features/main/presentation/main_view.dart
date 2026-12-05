import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/extensions/media_query_extensions.dart';
import '../../../core/extensions/nav_items_extensions.dart';
import '../../../core/navigation/app_routes.dart';
import '../../../core/themes/app_spacing.dart';
import '../../../core/themes/theme_extension.dart';
import '../../../core/widgets/fx/motion.dart';
import '../../app/presentation/bloc/app_bloc.dart';
import '../../app/presentation/bloc/app_state.dart';
import '../../app/presentation/widgets/settings_popup_menu.dart';
import '../../app/presentation/widgets/theme_toggle.dart';
import 'bloc/main_bloc.dart';
import 'bloc/main_event.dart';
import 'bloc/main_state.dart';
import 'widgets/pill_nav.dart';

/// Shell around the four sections. Navigation floats over the page as glass
/// pills; the page learns how much room they take through MediaQuery padding
/// (see `pagePadding`), so it can scroll underneath them.
class MainView extends StatefulWidget {
  const MainView(this._child, {super.key});

  final Widget _child;

  static const double _topChrome = 80;
  static const double _bottomChrome = 84;

  @override
  State<MainView> createState() => _MainViewState();
}

class _MainViewState extends State<MainView> {
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    final path = GoRouterState.of(context).uri.path;
    context.read<MainBloc>().add(MainSyncRouteEvent(path));
  }

  void _select(int index) {
    context.read<MainBloc>().add(MainNavigationEvent(index));
    context.go(AppRoutes.tabs[index].path);
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AppBloc, AppState>(
      buildWhen: (previous, current) {
        return previous.isMobileLayoutEnabled != current.isMobileLayoutEnabled;
      },
      builder: (context, _) {
        final isMobile = context.isMobileScreen;
        final media = MediaQuery.of(context);

        return Scaffold(
          body: BlocBuilder<MainBloc, MainState>(
            builder: (context, state) {
              return Stack(
                children: [
                  Positioned.fill(
                    child: MediaQuery(
                      data: media.copyWith(
                        padding: media.padding.copyWith(
                          top: media.padding.top + MainView._topChrome,
                          bottom:
                              media.padding.bottom +
                              (isMobile ? MainView._bottomChrome : 0),
                        ),
                      ),
                      child: widget._child,
                    ),
                  ),
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    child: SafeArea(
                      bottom: false,
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.sm),
                        child: isMobile
                            ? _MobileTopBar(currentIndex: state.currentIndex)
                            : _DesktopTopBar(
                                currentIndex: state.currentIndex,
                                onSelected: _select,
                              ),
                      ),
                    ),
                  ),
                  if (isMobile)
                    Positioned(
                      key: const ValueKey('bottomNav'),
                      left: 0,
                      right: 0,
                      bottom: 0,
                      child: SafeArea(
                        top: false,
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(
                            AppSpacing.sm,
                            0,
                            AppSpacing.sm,
                            AppSpacing.sm,
                          ),
                          child: PillNav(
                            currentIndex: state.currentIndex,
                            onSelected: _select,
                            compact: true,
                            expand: true,
                          ),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        );
      },
    );
  }
}

class _DesktopTopBar extends StatelessWidget {
  const _DesktopTopBar({required this.currentIndex, required this.onSelected});

  final int currentIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const GlassPill(child: _HomeLogo(size: 34, showName: true)),
        const Spacer(),
        PillNav(
          currentIndex: currentIndex,
          onSelected: onSelected,
          compact: context.screenWidth < MediaQueryExtensions.desktopScreen,
        ),
        const Spacer(),
        const GlassPill(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [ThemeToggle(), SettingsPopupMenu()],
          ),
        ),
      ],
    );
  }
}

class _MobileTopBar extends StatelessWidget {
  const _MobileTopBar({required this.currentIndex});

  final int currentIndex;

  @override
  Widget build(BuildContext context) {
    final title = context.getLocalizedNavItemLabel(
      AppRoutes.tabs[currentIndex],
    );

    return GlassPill(
      child: Row(
        children: [
          const _HomeLogo(size: 30),
          Expanded(
            child: Center(
              // The title rolls up into place; old one rolls out. Slide inside
              // a clip, no cross-fade.
              child: ClipRect(
                child: AnimatedSwitcher(
                  duration: Motion.medium,
                  switchInCurve: Motion.emphasized,
                  transitionBuilder: (child, animation) => SlideTransition(
                    position: Tween(
                      begin: const Offset(0, 1.2),
                      end: Offset.zero,
                    ).animate(animation),
                    child: child,
                  ),
                  child: Text(
                    title,
                    key: ValueKey(title),
                    style: context.textTheme.titleMedium,
                  ),
                ),
              ),
            ),
          ),
          const ThemeToggle(),
          const SettingsPopupMenu(),
        ],
      ),
    );
  }
}

/// The EK mark (and, on wide screens, the name) that leads home.
class _HomeLogo extends StatelessWidget {
  const _HomeLogo({required this.size, this.showName = false});

  final double size;
  final bool showName;

  /// A proper noun, so not localized.
  static const String _name = 'Emil Karamihov';

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: AppRoutes.home.name,
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: () {
          HapticFeedback.selectionClick();
          context.goNamed(AppRoutes.home.name);
          context.read<MainBloc>().add(MainSyncRouteEvent(AppRoutes.home.path));
        },
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.xxs,
            AppSpacing.xxs,
            showName ? AppSpacing.md : AppSpacing.xxs,
            AppSpacing.xxs,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SvgPicture.asset(AppAssets.logo, height: size, width: size),
              if (showName) ...[
                const SizedBox(width: AppSpacing.sm),
                Text(_name, style: context.textTheme.titleSmall),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
