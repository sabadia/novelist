import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

Map<String, Object?> arb(String locale) =>
    jsonDecode(File('lib/l10n/app_$locale.arb').readAsStringSync())
        as Map<String, Object?>;

Set<String> messages(Map<String, Object?> a) =>
    a.keys.where((k) => !k.startsWith('@')).toSet();

Set<String> placeholders(Object? text) =>
    RegExp(r'\{(\w+)\}').allMatches('$text').map((m) => m.group(1)!).toSet();

void main() {
  final en = arb('en');
  final bn = arb('bn');

  test('Bangla has every message English has, and no stray ones', () {
    expect(
      messages(bn).difference(messages(en)),
      isEmpty,
      reason: 'extra in bn',
    );
    expect(
      messages(en).difference(messages(bn)),
      isEmpty,
      reason: 'missing in bn',
    );
  });

  test('both languages use the same placeholders in every message', () {
    for (final key in messages(en)) {
      expect(placeholders(bn[key]), placeholders(en[key]), reason: key);
    }
  });

  test('every placeholder is declared where the template needs it', () {
    for (final key in messages(en)) {
      final used = placeholders(en[key]);
      if (used.isEmpty) continue;
      final meta = en['@$key'] as Map<String, Object?>?;
      final declared =
          (meta?['placeholders'] as Map<String, Object?>?)?.keys.toSet() ?? {};
      expect(declared, used, reason: key);
    }
  });

  test('no message is empty', () {
    for (final key in messages(en)) {
      expect('${en[key]}'.trim(), isNotEmpty, reason: 'en $key');
      expect('${bn[key]}'.trim(), isNotEmpty, reason: 'bn $key');
    }
  });

  test('Bangla messages are written in Bangla', () {
    final bangla = RegExp(r'[ঀ-৿]');
    // Product names, addresses and the like may stay as they are.
    const mayStayLatin = {
      'serverAddressHint',
      'languageEnglish',
      'charCount',
      'tierModels', // placeholders only
      'kindAnthropic', // a product name
      'heatLevel', // placeholders only
      'contentSummary', // placeholders only
      'kindGemini', // a product name
    };
    for (final key in messages(bn)) {
      if (mayStayLatin.contains(key)) continue;
      expect(bangla.hasMatch('${bn[key]}'), isTrue, reason: key);
    }
  });
}
