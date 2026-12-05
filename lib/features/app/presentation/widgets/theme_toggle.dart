import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/extensions/language_extensions.dart';
import '../../../../core/widgets/fx/motion.dart';
import '../bloc/app_bloc.dart';
import '../bloc/app_event.dart';
import '../bloc/app_state.dart';

/// Sun/moon button. The icons swap with a spin and a pop (rotation + scale,
/// no cross-fade).
class ThemeToggle extends StatelessWidget {
  const ThemeToggle({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AppBloc, AppState>(
      buildWhen: (previous, current) => previous.themeMode != current.themeMode,
      builder: (context, state) {
        final isDark = state.themeMode == ThemeMode.dark;

        return IconButton(
          tooltip: context.appLocalizations.darkMode,
          onPressed: () {
            HapticFeedback.mediumImpact();
            context.read<AppBloc>().add(const ToggleThemeEvent());
          },
          icon: AnimatedSwitcher(
            duration: Motion.slow,
            switchInCurve: Motion.spring,
            switchOutCurve: Curves.easeIn,
            transitionBuilder: (child, animation) => RotationTransition(
              turns: Tween<double>(begin: -0.35, end: 0).animate(animation),
              child: ScaleTransition(scale: animation, child: child),
            ),
            child: Icon(
              isDark ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
              key: ValueKey(isDark),
            ),
          ),
        );
      },
    );
  }
}
