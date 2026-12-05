import 'package:flutter/widgets.dart';

/// Motion rules for the whole app.
///
/// No animation here may use `Opacity`, `FadeTransition`, `AnimatedOpacity`,
/// `ShaderMask`, `BackdropFilter`, `ColorFiltered` or
/// `Clip.antiAliasWithSaveLayer`: each of those composites through a
/// saveLayer. Animate transforms, clips, and colour alpha instead.
extension MotionContext on BuildContext {
  /// The OS "reduce motion" setting. Looping animations stop and reveals
  /// show their end state immediately when it is on.
  bool get reduceMotion => MediaQuery.maybeDisableAnimationsOf(this) ?? false;
}

sealed class Motion {
  static const Duration fast = Duration(milliseconds: 180);
  static const Duration medium = Duration(milliseconds: 350);
  static const Duration slow = Duration(milliseconds: 700);

  static const Curve emphasized = Curves.easeOutCubic;
  static const Curve spring = Curves.easeOutBack;
}
