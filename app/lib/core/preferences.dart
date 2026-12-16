import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Set in `main` after the preferences have loaded (and in tests).
final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) => throw StateError('sharedPreferencesProvider was not overridden'),
);

/// The app's own version, such as `1.0.2`, read at start from the platform.
final appVersionProvider = Provider<String>(
  (ref) => throw StateError('appVersionProvider was not overridden'),
);
