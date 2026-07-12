import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:home_management_app/data/providers/theme_provider.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'ThemeModeNotifier always defaults to light and ignores persisted theme mode',
    () async {
      SharedPreferences.setMockInitialValues({
        'theme_mode': ThemeMode.dark.name,
      });
      final container = ProviderContainer();
      addTearDown(container.dispose);

      container.read(themeModeProvider.notifier);
      await Future<void>.delayed(const Duration(milliseconds: 20));

      expect(container.read(themeModeProvider), ThemeMode.light);
    },
  );

  test('ThemeModeNotifier does not change away from light mode', () async {
    SharedPreferences.setMockInitialValues({});
    final container = ProviderContainer();
    addTearDown(container.dispose);

    await container
        .read(themeModeProvider.notifier)
        .setThemeMode(ThemeMode.dark);
    final prefs = await SharedPreferences.getInstance();

    expect(container.read(themeModeProvider), ThemeMode.light);
    expect(prefs.getString('theme_mode'), isNull);
  });
}
