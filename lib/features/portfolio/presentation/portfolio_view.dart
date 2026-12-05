import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/extensions/language_extensions.dart';
import '../../../core/extensions/media_query_extensions.dart';
import '../../../core/themes/app_spacing.dart';
import '../../../core/widgets/fx/reveal.dart';
import '../../../core/widgets/section_heading.dart';
import '../../main/presentation/widgets/footer.dart';
import 'bloc/portfolio_bloc.dart';
import 'bloc/portfolio_state.dart';
import 'widgets/portfolio_category_card.dart';

class PortfolioView extends StatelessWidget {
  const PortfolioView({super.key});

  /// Tiles keep one height at every width: a ratio would squash the giant
  /// numeral on a four-column desktop row.
  static const double _tileHeight = 216;

  @override
  Widget build(BuildContext context) {
    final columns = context.gridChildCountAndRatio.columnCount;
    final lang = context.appLocalizations;
    final padding = context.pagePadding;

    return BlocBuilder<PortfolioBloc, PortfolioState>(
      builder: (context, state) {
        return CustomScrollView(
          slivers: [
            SliverPadding(
              padding: padding.copyWith(bottom: AppSpacing.xl),
              sliver: SliverToBoxAdapter(
                child: Reveal(
                  child: SectionHeading(
                    eyebrow: lang.portfolio,
                    title: lang.techStack,
                  ),
                ),
              ),
            ),
            SliverPadding(
              padding: padding.copyWith(top: 0, bottom: 0),
              sliver: SliverGrid.builder(
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: columns,
                  mainAxisExtent: _tileHeight,
                  crossAxisSpacing: AppSpacing.md,
                  mainAxisSpacing: AppSpacing.md,
                ),
                itemCount: state.categories.length,
                itemBuilder: (context, index) {
                  final category = state.categories[index];

                  return Reveal(
                    delay: Duration(milliseconds: 90 * index),
                    child: PortfolioCategoryCard(
                      category: category.route,
                      projectCount: category.projectCount,
                      onTap: () => context.goNamed(category.route.name),
                    ),
                  );
                },
              ),
            ),
            SliverPadding(
              padding: padding.copyWith(top: 0),
              sliver: const SliverToBoxAdapter(child: Footer()),
            ),
          ],
        );
      },
    );
  }
}
