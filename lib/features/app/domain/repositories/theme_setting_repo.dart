import 'package:material_ui/material_ui.dart';
import 'package:result_dart/result_dart.dart';

abstract interface class ThemeSettingRepo {
  ThemeMode get themeMode;

  AsyncResult<Unit> saveTheme(ThemeMode themeMode);
}
