import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'settings_service.dart';

/// Holds the app's ThemeMode and saves every change with SettingsService,
/// so the theme is already right on the next launch.
class ThemeCubit extends Cubit<ThemeMode> {
  final SettingsService _settings;
  ThemeCubit(this._settings, {required bool startDark})
      : super(startDark ? ThemeMode.dark : ThemeMode.light);

  bool get isDark => state == ThemeMode.dark;

  Future<void> setDark(bool value) async {
    await _settings.setDarkMode(value);
    emit(value ? ThemeMode.dark : ThemeMode.light);
  }
}
