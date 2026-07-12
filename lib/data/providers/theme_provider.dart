import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeModeNotifier extends StateNotifier<ThemeMode> {
  ThemeModeNotifier() : super(ThemeMode.light) {
    _clearPersistedThemeMode();
  }

  static const _key = 'theme_mode';

  Future<void> _clearPersistedThemeMode() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
    if (!mounted) return;
    state = ThemeMode.light;
  }

  Future<void> setThemeMode(ThemeMode _) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
    if (!mounted) return;
    state = ThemeMode.light;
  }
}

final themeModeProvider = StateNotifierProvider<ThemeModeNotifier, ThemeMode>((
  ref,
) {
  return ThemeModeNotifier();
});
