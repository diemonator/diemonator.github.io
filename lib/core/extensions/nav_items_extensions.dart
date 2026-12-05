import 'package:material_ui/material_ui.dart';

import '../navigation/app_routes.dart';
import 'language_extensions.dart';

extension NavItemsExtensions on BuildContext {
  String getLocalizedNavItemLabel(AppRoutes route) {
    return switch (route) {
      AppRoutes.home => appLocalizations.home,
      AppRoutes.portfolio => appLocalizations.portfolio,
      AppRoutes.profile => appLocalizations.profile,
      AppRoutes.contacts => appLocalizations.contacts,
      _ => throw UnimplementedError(),
    };
  }
}
