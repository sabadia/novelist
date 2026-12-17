import 'dart:ui' show Locale;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:novelist_app/core/preferences.dart';

/// The language of the app's own interface. It does not decide the language of
/// a novel, which belongs to the novel.
enum LocaleChoice {
  system,
  english,
  bangla;

  /// The locale to force, or null to follow the device.
  Locale? get locale => switch (this) {
    LocaleChoice.system => null,
    LocaleChoice.english => const Locale('en'),
    LocaleChoice.bangla => const Locale('bn'),
  };
}

/// Which of the app's languages to use for a device whose languages are [preferred], best first.
///
/// Flutter's own rule returns the *first* supported language when none matches, and the app's list
/// is alphabetical (Bangla, English), so a device set to French, or to no language at all, would get
/// Bangla. English is the app's default instead.
Locale resolveLocale(List<Locale>? preferred, Iterable<Locale> supported) {
  for (final wanted in preferred ?? const <Locale>[]) {
    for (final have in supported) {
      if (have.languageCode == wanted.languageCode) return have;
    }
  }
  return const Locale('en');
}

const _localeKey = 'ui.locale';

LocaleChoice readLocaleChoice(String? saved) =>
    LocaleChoice.values.asNameMap()[saved] ?? LocaleChoice.system;

class LocaleNotifier extends Notifier<LocaleChoice> {
  @override
  LocaleChoice build() => readLocaleChoice(
    ref.read(sharedPreferencesProvider).getString(_localeKey),
  );

  Future<void> set(LocaleChoice choice) async {
    state = choice;
    await ref
        .read(sharedPreferencesProvider)
        .setString(_localeKey, choice.name);
  }
}

final localeProvider = NotifierProvider<LocaleNotifier, LocaleChoice>(
  LocaleNotifier.new,
);
