import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Where a profile's token is kept. A token is a credential: it is never in
/// `shared_preferences`, a log, a URL or an error message.
abstract interface class TokenStore {
  Future<String?> read(String profileId);
  Future<void> write(String profileId, String token);
  Future<void> delete(String profileId);
}

/// The platform's secure storage: the Keychain on Apple systems, Keystore on
/// Android, DPAPI on Windows, libsecret on Linux. In a browser it is encrypted
/// storage whose key sits next to the data, so it only keeps the token from
/// being read casually.
class SecureTokenStore implements TokenStore {
  SecureTokenStore([FlutterSecureStorage? storage])
    : _storage = storage ?? const FlutterSecureStorage(mOptions: macOptions);

  /// The login Keychain. The newer data-protection one needs an entitlement
  /// that only a provisioned, signed build can carry, and these builds are not
  /// signed: with it, saving a token fails on macOS.
  static const macOptions = MacOsOptions(usesDataProtectionKeychain: false);

  final FlutterSecureStorage _storage;

  String _key(String id) => 'novelist.token.$id';

  @override
  Future<String?> read(String profileId) async {
    try {
      return await _storage.read(key: _key(profileId));
    } on Object {
      return null; // an unreadable store means "not signed in", not a crash
    }
  }

  @override
  Future<void> write(String profileId, String token) =>
      _storage.write(key: _key(profileId), value: token);

  @override
  Future<void> delete(String profileId) async {
    try {
      await _storage.delete(key: _key(profileId));
    } on Object {
      // nothing to remove
    }
  }
}

/// Kept only while the app runs.
class MemoryTokenStore implements TokenStore {
  final Map<String, String> _tokens = {};

  @override
  Future<String?> read(String profileId) async => _tokens[profileId];

  @override
  Future<void> write(String profileId, String token) async =>
      _tokens[profileId] = token;

  @override
  Future<void> delete(String profileId) async => _tokens.remove(profileId);
}
