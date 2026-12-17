import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';
import 'package:novelist_app/core/api.dart';
import 'package:novelist_app/core/app_error.dart';
import 'package:novelist_app/core/preferences.dart';
import 'package:novelist_app/features/auth/profiles_repository.dart';
import 'package:novelist_app/features/auth/server_profile.dart';
import 'package:novelist_app/features/auth/token_store.dart';
import 'package:novelist_client/novelist_client.dart';

/// Who a token belongs to, and how far it reaches.
@immutable
class Identity {
  const Identity({
    required this.tokenId,
    required this.name,
    required this.role,
    required this.grants,
    this.adultContent = false,
  });

  final String tokenId;
  final String name;
  final Role role;

  /// Novel id to the role the token holds on that novel.
  final Map<String, Role> grants;

  /// Whether the server's owner has allowed this token explicit novels.
  final bool adultContent;

  /// Whether this token may act as [needed] on [novelId]: an owner token on
  /// every novel, any other on the novels it was granted, at the lower of its
  /// own role and the grant's.
  bool can(Role needed, {String? novelId}) {
    if (role == Role.owner) return true;
    if (novelId == null) return role.atLeast(needed);
    final granted = grants[novelId];
    if (granted == null) return false;
    final effective = granted.index < role.index ? granted : role;
    return effective.atLeast(needed);
  }
}

/// Why the person is not signed in, when it is worth saying.
enum SignedOutReason {
  /// Nothing was ever set up, or the person signed out.
  none,

  /// The server refused the saved token (revoked, expired, or unknown).
  tokenRejected,

  /// The server could not be reached at start; the token is still saved.
  serverUnavailable,
}

sealed class SessionState {
  const SessionState();
}

class SignedOut extends SessionState {
  const SignedOut({
    this.profile,
    this.reason = SignedOutReason.none,
    this.error,
  });

  /// The server last used, so the connection screen can offer it again.
  final ServerProfile? profile;
  final SignedOutReason reason;
  final AppError? error;
}

class SignedIn extends SessionState {
  const SignedIn({
    required this.profile,
    required this.identity,
    required this.token,
    this.notSaved = false,
  });

  final ServerProfile profile;
  final Identity identity;

  /// Held in memory for requests; never shown, logged or put in a URL.
  final String token;

  /// The person asked to be remembered and the token could not be stored, so
  /// it lasts only until the app closes.
  final bool notSaved;

  @override
  String toString() => 'SignedIn(${profile.name}, ${identity.name})';
}

final profilesRepositoryProvider = Provider<ProfilesRepository>(
  (ref) => ProfilesRepository(ref.watch(sharedPreferencesProvider)),
);

/// Where tokens are kept between runs. Tests replace it.
final persistentTokenStoreProvider = Provider<TokenStore>(
  (ref) => SecureTokenStore(),
);

/// A network replacement for tests; null in the real app.
final httpAdapterProvider = Provider<HttpClientAdapter?>((ref) => null);

final sessionProvider = AsyncNotifierProvider<SessionNotifier, SessionState>(
  SessionNotifier.new,
);

/// The connection for the signed-in session, or null when signed out.
final apiProvider = Provider<ApiConnection?>((ref) {
  final session = ref.watch(sessionProvider).value;
  if (session is! SignedIn) return null;
  final api = ApiConnection(
    baseUrl: session.profile.url,
    token: session.token,
    adapter: ref.watch(httpAdapterProvider),
    onUnauthorized: () => ref.read(sessionProvider.notifier).expire(),
  );
  ref.onDispose(api.close);
  return api;
});

class SessionNotifier extends AsyncNotifier<SessionState> {
  final TokenStore _memory = MemoryTokenStore();

  ProfilesRepository get _profiles => ref.read(profilesRepositoryProvider);
  TokenStore get _persistent => ref.read(persistentTokenStoreProvider);

  @override
  Future<SessionState> build() async {
    final profile = _profiles.active();
    if (profile == null) return const SignedOut();
    final token =
        await _memory.read(profile.id) ?? await _persistent.read(profile.id);
    if (token == null) return SignedOut(profile: profile);
    try {
      final identity = await _identify(profile, token);
      return SignedIn(profile: profile, identity: identity, token: token);
    } on AppError catch (error) {
      if (error.kind == AppErrorKind.unauthenticated) {
        await _forgetToken(profile.id);
        return SignedOut(
          profile: profile,
          reason: SignedOutReason.tokenRejected,
        );
      }
      return SignedOut(
        profile: profile,
        reason: SignedOutReason.serverUnavailable,
        error: error,
      );
    }
  }

  Future<Identity> _identify(ServerProfile profile, String token) async {
    final api = ApiConnection(
      baseUrl: profile.url,
      token: token,
      adapter: ref.read(httpAdapterProvider),
    );
    try {
      final response = await guard(() => api.client.getTokensApi().tokensMe());
      final me = response.data;
      if (me == null) throw const AppError(AppErrorKind.unknown);
      return Identity(
        tokenId: me.tokenId,
        name: me.name,
        role: Role.fromApi(me.role),
        grants: {
          for (final entry in me.grants.entries)
            entry.key: Role.fromApi(entry.value),
        },
        adultContent: me.adultContent,
      );
    } finally {
      api.close();
    }
  }

  /// Signs in with a token. Throws [AppError] when the server refuses it or
  /// cannot be reached; nothing is saved then.
  ///
  /// With [remember] the token is kept in secure storage for the next run;
  /// without it, only until the app closes.
  Future<void> signInWithToken(
    ServerProfile profile,
    String token, {
    required bool remember,
  }) async {
    final cleaned = token.trim();
    final identity = await _identify(profile, cleaned);
    await _profiles.save(profile);
    await _profiles.setActive(profile.id);
    var notSaved = false;
    if (remember) {
      try {
        await _persistent.write(profile.id, cleaned);
        await _memory.delete(profile.id);
      } on Object {
        // No usable secure store (a web page over plain http, a Linux desktop
        // without a keyring): stay signed in for now rather than fail.
        notSaved = true;
        await _memory.write(profile.id, cleaned);
      }
    } else {
      await _memory.write(profile.id, cleaned);
      await _persistent.delete(profile.id);
    }
    state = AsyncData(
      SignedIn(
        profile: profile,
        identity: identity,
        token: cleaned,
        notSaved: notSaved,
      ),
    );
  }

  /// Swaps a pairing code for a token and signs in with it.
  Future<void> signInWithPairingCode(
    ServerProfile profile,
    String code, {
    required bool remember,
  }) async {
    final api = ApiConnection(
      baseUrl: profile.url,
      adapter: ref.read(httpAdapterProvider),
    );
    final String token;
    try {
      final response = await guard(
        () => api.client.getTokensApi().tokensRedeemPairing(
          pairingRedeem: PairingRedeem(
            (b) => b.code = code.trim().toUpperCase(),
          ),
        ),
      );
      final secret = response.data?.token;
      if (secret == null) throw const AppError(AppErrorKind.unknown);
      token = secret;
    } finally {
      api.close();
    }
    await signInWithToken(profile, token, remember: remember);
  }

  /// Forgets the token on this device; the server and its other tokens are
  /// untouched.
  Future<void> signOut() async {
    final current = state.value;
    final profile = switch (current) {
      SignedIn(:final profile) => profile,
      SignedOut(:final profile) => profile,
      null => null,
    };
    if (profile != null) await _forgetToken(profile.id);
    state = AsyncData(SignedOut(profile: profile));
  }

  /// The server refused the token while the app was in use.
  Future<void> expire() async {
    final current = state.value;
    if (current is! SignedIn) return;
    await _forgetToken(current.profile.id);
    state = AsyncData(
      SignedOut(
        profile: current.profile,
        reason: SignedOutReason.tokenRejected,
      ),
    );
  }

  /// Removes a server and its token from this device.
  Future<void> forgetServer(String profileId) async {
    await _forgetToken(profileId);
    await _profiles.remove(profileId);
    final current = state.value;
    final active = switch (current) {
      SignedIn(:final profile) => profile.id,
      SignedOut(:final profile) => profile?.id,
      null => null,
    };
    if (active == profileId) state = const AsyncData(SignedOut());
  }

  Future<void> _forgetToken(String profileId) async {
    await _memory.delete(profileId);
    await _persistent.delete(profileId);
  }
}
