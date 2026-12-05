import 'package:material_ui/material_ui.dart';

import '../../../../core/extensions/language_extensions.dart';
import '../../../../core/extensions/media_query_extensions.dart';
import '../../../../core/themes/app_colors.dart';
import '../../../../core/themes/app_spacing.dart';
import '../../../../core/themes/theme_extension.dart';
import '../../../../core/widgets/bullet_text.dart';
import '../../../../core/widgets/fx/fancy_card.dart';
import '../../../../core/widgets/fx/gradient_text.dart';
import '../../../../core/widgets/fx/motion.dart';
import '../../../../core/widgets/fx/reveal.dart';
import '../../domain/models/timeline_entry.dart';

/// One CV row: a glowing node on a rail that draws itself as the page
/// scrolls, beside a glass card with the entry's copy.
///
/// The rail is driven by scroll position alone (no ticker), so nothing loops
/// and reduce-motion simply shows it fully drawn.
class ProfileTimelineTile extends StatefulWidget {
  const ProfileTimelineTile({
    required this.entry,
    required this.isLast,
    this.index = 0,
    super.key,
  });

  final TimelineEntry entry;

  /// The last tile stops the connecting rail instead of running it off the
  /// bottom of the section.
  final bool isLast;

  /// Position in its timeline; staggers the reveal.
  final int index;

  @override
  State<ProfileTimelineTile> createState() => _ProfileTimelineTileState();
}

class _ProfileTimelineTileState extends State<ProfileTimelineTile> {
  static const double _nodeSize = 44;
  static const double _nodeTop = AppSpacing.lg - 2;

  /// The rail has drawn through this tile once the line at this fraction of
  /// the screen height has passed its bottom.
  static const double _drawLine = 0.8;

  final ValueNotifier<double> _progress = ValueNotifier(0);
  ScrollPosition? _position;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _position?.removeListener(_update);
    _position = null;

    if (context.reduceMotion) {
      _progress.value = 1;
      return;
    }
    _position = Scrollable.maybeOf(context)?.position?..addListener(_update);
    WidgetsBinding.instance.addPostFrameCallback((_) => _update());
  }

  void _update() {
    if (!mounted) {
      return;
    }
    final box = context.findRenderObject() as RenderBox?;
    if (box == null || !box.attached || !box.hasSize) {
      return;
    }
    final position = _position;
    // At the very end of the page the last tiles may never reach the line;
    // finish them so the rail is never left half drawn.
    if (position != null &&
        position.hasContentDimensions &&
        position.pixels >= position.maxScrollExtent - 1) {
      _progress.value = 1;
      return;
    }

    final top = box.localToGlobal(Offset.zero).dy;
    final line = MediaQuery.sizeOf(context).height * _drawLine;
    final progress = ((line - top - _nodeTop) / box.size.height).clamp(
      0.0,
      1.0,
    );
    // Never undraw: the rail stays put once it has been revealed.
    if (progress > _progress.value) {
      _progress.value = progress;
    }
  }

  @override
  void dispose() {
    _position?.removeListener(_update);
    _progress.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final gap = context.isMobileScreen ? AppSpacing.sm : AppSpacing.lg;

    return Stack(
      children: [
        Positioned(
          left: 0,
          top: 0,
          bottom: 0,
          width: _nodeSize,
          child: CustomPaint(
            painter: _RailPainter(
              progress: _progress,
              colors: context.colors,
              start: _nodeTop + _nodeSize / 2,
              isLast: widget.isLast,
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.only(
            left: _nodeSize + gap,
            bottom: widget.isLast ? 0 : AppSpacing.lg,
          ),
          child: Reveal(
            delay: Duration(milliseconds: 60 * (widget.index % 4)),
            // Stack children get loose constraints; stretch so short entries
            // match the width of long ones.
            child: SizedBox(
              width: double.infinity,
              child: FancyCard(tilt: false, child: _EntryCopy(widget.entry)),
            ),
          ),
        ),
        Positioned(
          left: 0,
          top: _nodeTop,
          child: ValueListenableBuilder<double>(
            valueListenable: _progress,
            builder: (context, progress, _) =>
                _Node(icon: widget.entry.icon, lit: progress > 0),
          ),
        ),
      ],
    );
  }
}

/// Circular node: quiet glass until the rail reaches it, then it pops into a
/// glowing brand-gradient disc.
class _Node extends StatelessWidget {
  const _Node({required this.icon, required this.lit});

  final IconData icon;
  final bool lit;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final duration = context.reduceMotion ? Duration.zero : Motion.medium;

    return AnimatedScale(
      scale: lit ? 1 : 0.82,
      duration: duration,
      curve: Motion.spring,
      child: AnimatedContainer(
        duration: duration,
        width: _ProfileTimelineTileState._nodeSize,
        height: _ProfileTimelineTileState._nodeSize,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: lit ? null : AppColors.glass(colors),
          gradient: lit ? AppColors.brandGradient(colors) : null,
          border: Border.all(
            color: lit
                ? colors.onPrimary.withValues(alpha: 0.35)
                : colors.outlineVariant,
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: colors.primary.withValues(alpha: lit ? 0.45 : 0),
              blurRadius: 22,
              spreadRadius: -2,
            ),
            BoxShadow(
              color: colors.tertiary.withValues(alpha: lit ? 0.25 : 0),
              blurRadius: 36,
              spreadRadius: -6,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Icon(
          icon,
          size: 20,
          color: lit ? colors.onPrimary : colors.onSurfaceVariant,
        ),
      ),
    );
  }
}

/// Faint full-length track with the brand-gradient stroke drawn over it up to
/// [progress], tipped with a glowing spark while it is still travelling.
class _RailPainter extends CustomPainter {
  _RailPainter({
    required this.progress,
    required this.colors,
    required this.start,
    required this.isLast,
  }) : super(repaint: progress);

  final ValueNotifier<double> progress;
  final ColorScheme colors;
  final double start;
  final bool isLast;

  @override
  void paint(Canvas canvas, Size size) {
    if (isLast) {
      return;
    }
    final x = size.width / 2;
    final end = size.height + start;
    final top = Offset(x, start);

    canvas.drawLine(
      top,
      Offset(x, end),
      Paint()
        ..color = colors.outlineVariant
        ..strokeWidth = 2,
    );

    final t = progress.value;
    if (t <= 0) {
      return;
    }
    final head = Offset(x, start + (end - start) * t);
    final shader = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: AppColors.brand(colors),
    ).createShader(Rect.fromPoints(top, Offset(x + 1, end)));

    canvas
      // Soft halo under the stroke.
      ..drawLine(
        top,
        head,
        Paint()
          ..strokeWidth = 6
          ..strokeCap = StrokeCap.round
          ..color = colors.primary.withValues(alpha: 0.3)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
      )
      ..drawLine(
        top,
        head,
        Paint()
          ..shader = shader
          ..strokeWidth = 2.5
          ..strokeCap = StrokeCap.round,
      );

    if (t < 1) {
      canvas
        ..drawCircle(
          head,
          8,
          Paint()
            ..color = colors.tertiary.withValues(alpha: 0.45)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
        )
        ..drawCircle(head, 3.5, Paint()..color = colors.tertiary);
    }
  }

  @override
  bool shouldRepaint(_RailPainter oldDelegate) {
    return oldDelegate.colors != colors ||
        oldDelegate.isLast != isLast ||
        oldDelegate.start != start ||
        oldDelegate.progress != progress;
  }
}

class _EntryCopy extends StatelessWidget {
  const _EntryCopy(this.entry);

  final TimelineEntry entry;

  @override
  Widget build(BuildContext context) {
    final lang = context.appLocalizations;
    final colors = context.colors;
    final text = context.textTheme;
    final location = entry.location?.call(lang);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: [
            _Chip(
              icon: Icons.schedule_rounded,
              label: entry.time(lang),
              accent: true,
            ),
            if (location != null)
              _Chip(icon: Icons.place_outlined, label: location),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        SelectableText(entry.organisation, style: text.titleLarge),
        const SizedBox(height: AppSpacing.xxs),
        GradientText(
          entry.position(lang),
          style: text.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
        if (entry.tasks.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.md),
          Container(
            height: 1,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  colors.outlineVariant,
                  colors.outlineVariant.withValues(alpha: 0),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          ...entry.tasks.map((task) => BulletText(task(lang))),
        ],
      ],
    );
  }
}

/// Date / place pill. The accent one carries a gradient-tinted fill.
class _Chip extends StatelessWidget {
  const _Chip({required this.icon, required this.label, this.accent = false});

  final IconData icon;
  final String label;
  final bool accent;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final fg = accent ? colors.primary : colors.onSurfaceVariant;

    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: accent
            ? LinearGradient(
                colors: [
                  colors.primary.withValues(alpha: 0.14),
                  colors.tertiary.withValues(alpha: 0.10),
                ],
              )
            : null,
        color: accent ? null : colors.onSurface.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
        border: Border.all(
          color: accent
              ? colors.primary.withValues(alpha: 0.3)
              : colors.outlineVariant,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.xxs + 1,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: fg),
            const SizedBox(width: AppSpacing.xxs + 2),
            Flexible(
              child: SelectableText(
                label,
                style: context.textTheme.labelMedium?.copyWith(color: fg),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
