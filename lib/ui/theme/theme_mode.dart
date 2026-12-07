import 'package:flutter/material.dart';

const kThemeMode = 'theme_mode'; // system | light | dark | auto
const themeModes = ['system', 'light', 'dark', 'auto'];

/// "auto" = dark from 20:00 until 06:00 IST, otherwise follows the system.
/// Pure so it can be tested with a fixed clock.
ThemeMode themeModeFor(String? setting, DateTime now) {
  switch (setting) {
    case 'light':
      return ThemeMode.light;
    case 'dark':
      return ThemeMode.dark;
    case 'auto':
      final hour = now.toUtc().add(const Duration(hours: 5, minutes: 30)).hour;
      return hour >= 20 || hour < 6 ? ThemeMode.dark : ThemeMode.system;
    default:
      return ThemeMode.system;
  }
}
