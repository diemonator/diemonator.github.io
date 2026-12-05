import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:material_ui/material_ui.dart';

part 'app_settings.freezed.dart';
part 'app_settings.g.dart';

@freezed
sealed class AppSettings with _$AppSettings {
  const factory AppSettings({
    required String languageCode,
    required String theme,
    required bool isMobileLayoutEnabled,
    String? scriptCode,
    String? countryCode,
  }) = _AppSettings;

  factory AppSettings.fromJson(Map<String, Object?> json) =>
      _$AppSettingsFromJson(json);

  const AppSettings._();

  ThemeMode get themeState => ThemeMode.values.byName(theme);

  Locale get localeDate => Locale(languageCode, countryCode);
}
