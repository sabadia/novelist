// The platform files that decide whether a released build works at all. CI
// builds debug Android and never runs the macOS app, so nothing else would
// notice a missing line.
import 'dart:io';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:novelist_app/features/auth/token_store.dart';

String read(String path) => File(path).readAsStringSync();

bool grants(String entitlements, String key) =>
    RegExp('<key>${RegExp.escape(key)}</key>\\s*<true/>')
        .hasMatch(entitlements);

void main() {
  test('a release Android build may use the network', () {
    expect(
      read('android/app/src/main/AndroidManifest.xml'),
      contains('android.permission.INTERNET'),
    );
  });

  test('the macOS app may make outgoing connections', () {
    for (final file in [
      'macos/Runner/Release.entitlements',
      'macos/Runner/DebugProfile.entitlements',
    ]) {
      expect(
        grants(read(file), 'com.apple.security.network.client'),
        isTrue,
        reason: file,
      );
    }
  });

  test('iOS can say why it looks on the local network', () {
    expect(
      read('ios/Runner/Info.plist'),
      contains('NSLocalNetworkUsageDescription'),
    );
  });

  test('tokens on macOS need no provisioned entitlement', () {
    expect(
      SecureTokenStore.macOptions.toMap()['usesDataProtectionKeychain'],
      'false',
    );
    expect(SecureTokenStore.macOptions, isA<MacOsOptions>());
  });
}
