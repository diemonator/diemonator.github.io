import 'package:material_ui/material_ui.dart';

import '../../themes/app_colors.dart';

/// Text filled with the brand gradient through `TextStyle.foreground`.
/// ShaderMask would do the same with a saveLayer; a shader on the paint does
/// it for free.
class GradientText extends StatelessWidget {
  const GradientText(
    this.text, {
    this.style,
    this.textAlign,
    this.colors,
    this.selectable = true,
    super.key,
  });

  final String text;
  final TextStyle? style;
  final TextAlign? textAlign;

  /// Defaults to [AppColors.brand].
  final List<Color>? colors;
  final bool selectable;

  @override
  Widget build(BuildContext context) {
    final base = DefaultTextStyle.of(context).style.merge(style);
    final stops = colors ?? AppColors.brand(Theme.of(context).colorScheme);

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth.isFinite
            ? constraints.maxWidth
            : 600;
        final height = (base.fontSize ?? 16) * (base.height ?? 1.2) * 2;
        final paint = Paint()
          ..shader = LinearGradient(colors: stops)
              .createShader(Rect.fromLTWH(0, 0, width.toDouble(), height));

        // A style can't carry both a colour and a foreground paint, so the
        // gradient style is rebuilt from the metrics alone.
        final gradientStyle = TextStyle(
          fontSize: base.fontSize,
          fontWeight: base.fontWeight,
          fontStyle: base.fontStyle,
          fontFamily: base.fontFamily,
          fontFamilyFallback: base.fontFamilyFallback,
          height: base.height,
          letterSpacing: base.letterSpacing,
          wordSpacing: base.wordSpacing,
          foreground: paint,
        );

        return selectable
            ? SelectableText(text, style: gradientStyle, textAlign: textAlign)
            : Text(text, style: gradientStyle, textAlign: textAlign);
      },
    );
  }
}
