import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/themes/app_colors.dart';
import '../../../../core/themes/app_spacing.dart';
import '../../../../core/themes/theme_extension.dart';
import '../../../../core/widgets/fx/motion.dart';

/// The cover photo in a rounded frame, drifting against the scroll. A [Flow]
/// repositions the oversized image at paint time, so scrolling never
/// rebuilds or relayouts anything.
class ParallaxCover extends StatelessWidget {
  const ParallaxCover({super.key});

  /// Extra image height that the drift travels through.
  static const double _overscan = 0.3;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final scrollable = context.reduceMotion
        ? null
        : Scrollable.maybeOf(context);

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
        gradient: AppColors.brandGradient(colors),
        boxShadow: [
          BoxShadow(
            color: colors.primary.withValues(alpha: 0.25),
            blurRadius: 40,
            spreadRadius: -12,
            offset: const Offset(0, 20),
          ),
        ],
      ),
      child: Padding(
        // The gradient shows as a thin glowing frame.
        padding: const EdgeInsets.all(2),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppSpacing.radiusXl - 2),
          child: AspectRatio(
            aspectRatio: 1280 / 672,
            child: Flow(
              delegate: _ParallaxDelegate(
                scrollable: scrollable,
                frameContext: context,
              ),
              children: const [
                Image(image: AssetImage(AppAssets.cover), fit: BoxFit.cover),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ParallaxDelegate extends FlowDelegate {
  _ParallaxDelegate({required this.scrollable, required this.frameContext})
    : super(repaint: scrollable?.position);

  final ScrollableState? scrollable;
  final BuildContext frameContext;

  @override
  BoxConstraints getConstraintsForChild(int i, BoxConstraints constraints) {
    return BoxConstraints.tightFor(
      width: constraints.maxWidth,
      height: constraints.maxHeight * (1 + ParallaxCover._overscan),
    );
  }

  @override
  void paintChildren(FlowPaintingContext context) {
    final overflow = context.getChildSize(0)!.height - context.size.height;
    var fraction = 0.5;

    final scrollable = this.scrollable;
    final frame = frameContext.findRenderObject() as RenderBox?;
    final viewport = scrollable?.context.findRenderObject() as RenderBox?;
    if (frame != null && frame.attached && viewport != null) {
      final top = frame.localToGlobal(Offset.zero, ancestor: viewport).dy;
      // 0 when the frame enters at the bottom, 1 when it leaves at the top.
      final travel = viewport.size.height + frame.size.height;
      fraction = ((viewport.size.height - top) / travel).clamp(0.0, 1.0);
    }

    context.paintChild(
      0,
      transform: Matrix4.translationValues(0, -overflow * fraction, 0),
    );
  }

  @override
  bool shouldRepaint(_ParallaxDelegate oldDelegate) {
    return oldDelegate.scrollable != scrollable ||
        oldDelegate.frameContext != frameContext;
  }
}
