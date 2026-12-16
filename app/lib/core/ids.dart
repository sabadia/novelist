import 'dart:math';

/// A random key for an `Idempotency-Key` header: sending the same key again
/// returns the original answer instead of starting a second job. 32 hex
/// characters match the server's pattern (letters, digits and `._:-`, up to 128).
String newIdempotencyKey([Random? random]) {
  final source = random ?? Random.secure();
  return List.generate(32, (_) => source.nextInt(16).toRadixString(16)).join();
}
