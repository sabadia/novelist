import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart' show ThemeMode;
import 'package:novelist_app/design/accent.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:system_theme/system_theme.dart';

enum Density { comfortable, compact }

/// How the app looks, kept on this device only.
@immutable
class ThemeSettings {
  const ThemeSettings({
    this.mode = ThemeMode.system,
    this.accent = AccentChoice.system,
    this.density = Density.comfortable,
  });

  final ThemeMode mode;
  final AccentChoice accent;
  final Density density;

  ThemeSettings copyWith({
    ThemeMode? mode,
    AccentChoice? accent,
    Density? density,
  }) => ThemeSettings(
    mode: mode ?? this.mode,
    accent: accent ?? this.accent,
    density: density ?? this.density,
  );

  @override
  bool operator ==(Object other) =>
      other is ThemeSettings &&
      other.mode == mode &&
      other.accent == accent &&
      other.density == density;

  @override
  int get hashCode => Object.hash(mode, accent, density);
}

const _modeKey = 'theme.mode';
const _accentKey = 'theme.accent';
const _densityKey = 'theme.density';

/// Reads settings, ignoring anything that is not valid so a damaged value
/// never stops the app from starting.
ThemeSettings readThemeSettings(SharedPreferences prefs) {
  ThemeMode mode() {
    final name = prefs.getString(_modeKey);
    return ThemeMode.values.asNameMap()[name] ?? ThemeMode.system;
  }

  Density density() {
    final name = prefs.getString(_densityKey);
    return Density.values.asNameMap()[name] ?? Density.comfortable;
  }

  return ThemeSettings(
    mode: mode(),
    accent: AccentChoice.decode(prefs.getString(_accentKey)),
    density: density(),
  );
}

/// Set in `main` after the preferences have loaded.
final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) => throw StateError('sharedPreferencesProvider was not overridden'),
);

class ThemeSettingsNotifier extends Notifier<ThemeSettings> {
  @override
  ThemeSettings build() =>
      readThemeSettings(ref.read(sharedPreferencesProvider));

  Future<void> setMode(ThemeMode mode) async {
    state = state.copyWith(mode: mode);
    await ref.read(sharedPreferencesProvider).setString(_modeKey, mode.name);
  }

  Future<void> setAccent(AccentChoice accent) async {
    state = state.copyWith(accent: accent);
    await ref
        .read(sharedPreferencesProvider)
        .setString(_accentKey, accent.encode());
  }

  Future<void> setDensity(Density density) async {
    state = state.copyWith(density: density);
    await ref
        .read(sharedPreferencesProvider)
        .setString(_densityKey, density.name);
  }
}

final themeSettingsProvider =
    NotifierProvider<ThemeSettingsNotifier, ThemeSettings>(
      ThemeSettingsNotifier.new,
    );

/// The colour [SystemTheme] answers with where the platform has no accent.
/// It is transparent and odd on purpose, so it can never be mistaken for a
/// real accent.
const noSystemAccent = Color(0x01000001);

/// The operating system's accent colour, or null where there is none. It is
/// read at start, again when the app comes back to the front (platforms other
/// than Windows do not announce a change), and on Windows as it changes.
class SystemAccentNotifier extends Notifier<Color?>
    with WidgetsBindingObserver {
  StreamSubscription<SystemAccentColor>? _changes;

  @override
  Color? build() {
    SystemTheme.fallbackColor = noSystemAccent;
    WidgetsBinding.instance.addObserver(this);
    ref.onDispose(() {
      WidgetsBinding.instance.removeObserver(this);
      unawaited(_changes?.cancel());
    });
    unawaited(_load());
    return null;
  }

  Future<void> _load() async {
    if (!defaultTargetPlatform.supportsAccentColor) return;
    try {
      await SystemTheme.accentColor.load();
    } on Object {
      return; // no accent is a normal answer, not an error
    }
    _publish(SystemTheme.accentColor.accent);
    _changes ??= SystemTheme.onChange.listen((c) => _publish(c.accent));
  }

  void _publish(Color color) {
    state = color == noSystemAccent ? null : color.withValues(alpha: 1);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) unawaited(_load());
  }
}

final systemAccentProvider = NotifierProvider<SystemAccentNotifier, Color?>(
  SystemAccentNotifier.new,
);
