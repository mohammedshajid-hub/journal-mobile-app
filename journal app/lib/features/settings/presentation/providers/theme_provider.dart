import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:office_life_tracker/core/storage/hive_storage.dart';

final themeProvider = StateNotifierProvider<ThemeNotifier, ThemeMode>((ref) {
  return ThemeNotifier();
});

class ThemeNotifier extends StateNotifier<ThemeMode> {
  ThemeNotifier() : super(ThemeMode.system) {
    _loadTheme();
  }

  void _loadTheme() {
    final modeIndex = HiveStorage.settingsBox.get('theme_mode', defaultValue: 0) as int;
    state = ThemeMode.values[modeIndex];
  }

  void setThemeMode(ThemeMode mode) {
    state = mode;
    HiveStorage.settingsBox.put('theme_mode', mode.index);
  }
}
