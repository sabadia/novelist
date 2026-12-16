import 'dart:ui' show Color;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show ThemeMode;
import 'package:novelist_app/design/accent.dart';
import 'package:novelist_app/core/preferences.dart';
import 'package:novelist_app/design/theme_settings.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<ProviderContainer> containerWith(Map<String, Object> saved) async {
  SharedPreferences.setMockInitialValues(saved);
  final prefs = await SharedPreferences.getInstance();
  final container = ProviderContainer(
    overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
  );
  addTearDown(container.dispose);
  return container;
}

void main() {
  test('the defaults follow the system and use the system accent', () async {
    final container = await containerWith({});
    final settings = container.read(themeSettingsProvider);
    expect(settings.mode, ThemeMode.system);
    expect(settings.accent, AccentChoice.system);
    expect(settings.density, Density.comfortable);
  });

  test('a change is applied at once and kept for the next start', () async {
    final container = await containerWith({});
    final notifier = container.read(themeSettingsProvider.notifier);
    await notifier.setMode(ThemeMode.dark);
    await notifier.setAccent(AccentChoice.custom(const Color(0xFFFF3366)));
    await notifier.setDensity(Density.compact);
    expect(container.read(themeSettingsProvider).mode, ThemeMode.dark);

    final prefs = container.read(sharedPreferencesProvider);
    final again = readThemeSettings(prefs);
    expect(again.mode, ThemeMode.dark);
    expect(again.accent, AccentChoice.custom(const Color(0xFFFF3366)));
    expect(again.density, Density.compact);
  });

  test('damaged saved values fall back to the defaults, one by one', () async {
    final container = await containerWith({
      'theme.mode': 'sepia',
      'theme.accent': 'custom:not-a-colour',
      'theme.density': 'cosy',
    });
    final settings = container.read(themeSettingsProvider);
    expect(settings.mode, ThemeMode.system);
    expect(settings.accent, AccentChoice.system);
    expect(settings.density, Density.comfortable);
  });

  test('one good value survives next to a bad one', () async {
    final container = await containerWith({
      'theme.mode': 'light',
      'theme.accent': 'rainbow',
    });
    final settings = container.read(themeSettingsProvider);
    expect(settings.mode, ThemeMode.light);
    expect(settings.accent, AccentChoice.system);
  });
}
