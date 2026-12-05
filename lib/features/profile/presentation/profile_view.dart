import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/extensions/language_extensions.dart';
import '../../../core/extensions/media_query_extensions.dart';
import '../../../core/themes/app_colors.dart';
import '../../../core/themes/app_spacing.dart';
import '../../../core/themes/theme_extension.dart';
import '../../../core/widgets/fx/fancy_card.dart';
import '../../../core/widgets/fx/reveal.dart';
import '../../../core/widgets/section_heading.dart';
import '../../main/presentation/widgets/footer.dart';
import '../domain/models/timeline_entry.dart';
import 'bloc/profile_bloc.dart';
import 'bloc/profile_state.dart';
import 'widgets/profile_timeline_tile.dart';

class ProfileView extends StatelessWidget {
  const ProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    final lang = context.appLocalizations;

    return BlocBuilder<ProfileBloc, ProfileState>(
      builder: (context, state) {
        return ListView(
          padding: context.pagePadding,
          children: [
            Reveal(
              child: SectionHeading(
                eyebrow: lang.profile,
                title: lang.personalProfile,
                style: context.textTheme.displaySmall,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Reveal(
              delay: const Duration(milliseconds: 120),
              child: _Intro(lang.personalDescription),
            ),
            const SizedBox(height: AppSpacing.xxl),
            _Timeline(title: lang.workExperience, entries: state.work),
            const SizedBox(height: AppSpacing.xxl),
            _Timeline(title: lang.education, entries: state.education),
            const Footer(),
          ],
        );
      },
    );
  }
}

/// The personal description in a glass card with a gradient accent bar.
class _Intro extends StatelessWidget {
  const _Intro(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return FancyCard(
      tilt: false,
      padding: EdgeInsets.all(
        context.isMobileScreen ? AppSpacing.lg : AppSpacing.xl,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 4,
            height: 56,
            decoration: BoxDecoration(
              gradient: AppColors.brandGradient(
                colors,
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
              borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
            ),
          ),
          const SizedBox(width: AppSpacing.lg),
          Expanded(
            child: SelectableText(
              text,
              style: context.textTheme.bodyLarge?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Timeline extends StatelessWidget {
  const _Timeline({required this.title, required this.entries});

  final String title;
  final List<TimelineEntry> entries;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Reveal(child: SectionHeading(title: title)),
        const SizedBox(height: AppSpacing.xl),
        for (final (index, entry) in entries.indexed)
          ProfileTimelineTile(
            entry: entry,
            index: index,
            isLast: index == entries.length - 1,
          ),
      ],
    );
  }
}
