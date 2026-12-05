import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/extensions/language_extensions.dart';
import '../../../core/extensions/media_query_extensions.dart';
import '../../../core/navigation/app_routes.dart';
import '../../../core/themes/app_colors.dart';
import '../../../core/themes/app_spacing.dart';
import '../../../core/themes/theme_extension.dart';
import '../../../core/widgets/fx/fancy_card.dart';
import '../../../core/widgets/fx/gradient_text.dart';
import '../../../core/widgets/fx/motion.dart';
import '../../../core/widgets/fx/reveal.dart';
import '../../../core/widgets/section_heading.dart';
import '../../main/presentation/widgets/footer.dart';
import '../../main/presentation/widgets/pill_nav.dart';
import 'bloc/portfolio_detail_bloc.dart';
import 'bloc/portfolio_detail_event.dart';
import 'bloc/portfolio_detail_state.dart';
import 'widgets/portfolio_project_card.dart';

class PortfolioDetailView extends StatefulWidget {
  const PortfolioDetailView({super.key});

  @override
  State<PortfolioDetailView> createState() => _PortfolioDetailViewState();
}

class _PortfolioDetailViewState extends State<PortfolioDetailView> {
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    // Read here rather than in the bloc: the route name is router state, and
    // it changes when the user navigates between sibling categories.
    context.read<PortfolioDetailBloc>().add(
      PortfolioDetailLoadEvent(GoRouterState.of(context).name),
    );
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.appLocalizations;
    final safe = MediaQuery.paddingOf(context);
    // Outside the shell: only the system safe area, plus room for the
    // floating back pill.
    final padding = context.contentPadding.copyWith(
      top: safe.top + 96,
      bottom: safe.bottom + AppSpacing.xl,
    );

    return BlocBuilder<PortfolioDetailBloc, PortfolioDetailState>(
      builder: (context, state) {
        return Scaffold(
          backgroundColor: Colors.transparent,
          body: Stack(
            children: [
              CustomScrollView(
                slivers: [
                  SliverPadding(
                    padding: padding.copyWith(bottom: AppSpacing.xl),
                    sliver: SliverToBoxAdapter(
                      child: Reveal(
                        child: Column(
                          crossAxisAlignment: .start,
                          children: [
                            EyebrowPill(lang.portfolio),
                            const SizedBox(height: AppSpacing.md),
                            GradientText(
                              state.title,
                              style: context.textTheme.displayLarge,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  SliverPadding(
                    padding: padding.copyWith(top: 0, bottom: 0),
                    sliver: state.isEmpty
                        ? SliverToBoxAdapter(
                            child: Reveal(
                              child: _EmptyState(lang.underConstruction),
                            ),
                          )
                        : SliverList.separated(
                            itemCount: state.projects.length,
                            separatorBuilder: (context, index) =>
                                const SizedBox(height: AppSpacing.lg),
                            itemBuilder: (context, index) => Reveal(
                              delay: Duration(
                                milliseconds: index < 2 ? 120 * index : 0,
                              ),
                              child: PortfolioProjectCard(
                                project: state.projects[index],
                                index: index,
                              ),
                            ),
                          ),
                  ),
                  SliverPadding(
                    padding: padding.copyWith(top: 0),
                    sliver: const SliverToBoxAdapter(child: Footer()),
                  ),
                ],
              ),
              Positioned(
                top: safe.top + AppSpacing.md,
                left: context.contentPadding.left,
                child: _BackPill(label: lang.portfolio),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState(this.message);

  final String message;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return FancyCard(
      tilt: false,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.xxl,
      ),
      child: Column(
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              shape: .circle,
              gradient: AppColors.brandGradient(colors),
            ),
            child: Icon(
              Icons.construction_rounded,
              size: 34,
              color: colors.onPrimary,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          SelectableText(
            message,
            textAlign: TextAlign.center,
            style: context.textTheme.titleLarge,
          ),
        ],
      ),
    );
  }
}

/// Floating glass back button; pops when there is history (in-app
/// navigation), otherwise goes to the grid (deep link / refresh).
class _BackPill extends StatefulWidget {
  const _BackPill({required this.label});

  final String label;

  @override
  State<_BackPill> createState() => _BackPillState();
}

class _BackPillState extends State<_BackPill> {
  bool _pressed = false;
  bool _hovered = false;

  void _back() {
    HapticFeedback.lightImpact();
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.portfolio.path);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Semantics(
      button: true,
      label: MaterialLocalizations.of(context).backButtonTooltip,
      excludeSemantics: true,
      child: FocusableActionDetector(
        mouseCursor: SystemMouseCursors.click,
        onShowHoverHighlight: (hovered) => setState(() => _hovered = hovered),
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              _back();
              return null;
            },
          ),
        },
        child: GestureDetector(
          onTapDown: (_) => setState(() => _pressed = true),
          onTapUp: (_) => setState(() => _pressed = false),
          onTapCancel: () => setState(() => _pressed = false),
          onTap: _back,
          child: AnimatedScale(
            scale: _pressed ? 0.94 : 1,
            duration: Motion.fast,
            curve: Motion.emphasized,
            child: GlassPill(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.xxs + 2,
                AppSpacing.xxs + 2,
                AppSpacing.md,
                AppSpacing.xxs + 2,
              ),
              child: Row(
                mainAxisSize: .min,
                children: [
                  AnimatedContainer(
                    duration: Motion.fast,
                    width: 36,
                    height: 36,
                    transform: Matrix4.translationValues(
                      _hovered ? -2 : 0,
                      0,
                      0,
                    ),
                    decoration: BoxDecoration(
                      shape: .circle,
                      gradient: AppColors.brandGradient(colors),
                    ),
                    child: Icon(
                      Icons.arrow_back_rounded,
                      size: 20,
                      color: colors.onPrimary,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Text(widget.label, style: context.textTheme.labelLarge),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
