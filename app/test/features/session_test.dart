import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:novelist_app/core/api.dart';
import 'package:novelist_app/core/app_error.dart';
import 'package:novelist_app/core/preferences.dart';
import 'package:novelist_app/features/auth/server_profile.dart';
import 'package:novelist_app/features/auth/session.dart';
import 'package:novelist_app/features/auth/token_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/fake_server.dart';

const home = ServerProfile(id: 'p1', name: 'Home', url: 'http://novelist.test');

class Harness {
  Harness(this.container, this.tokens, this.server);
  final ProviderContainer container;
  final MemoryTokenStore tokens;
  final FakeServer server;

  SessionNotifier get notifier => container.read(sessionProvider.notifier);
  SessionState? get state => container.read(sessionProvider).value;
}

/// A store that cannot be written, like a web page over plain http.
class UnwritableStore extends MemoryTokenStore {
  @override
  Future<void> write(String profileId, String token) =>
      throw StateError('no secure storage here');
}

Future<Harness> start({
  Map<String, Object> prefs = const {},
  Map<String, String> tokens = const {},
  FakeServer? server,
  HttpClientAdapter? adapter,
  MemoryTokenStore? persistent,
}) async {
  SharedPreferences.setMockInitialValues(prefs);
  final store = persistent ?? MemoryTokenStore();
  for (final entry in tokens.entries) {
    await store.write(entry.key, entry.value);
  }
  final fake = server ?? defaultServer();
  final container = ProviderContainer(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(
        await SharedPreferences.getInstance(),
      ),
      persistentTokenStoreProvider.overrideWithValue(store),
      httpAdapterProvider.overrideWithValue(adapter ?? fake),
    ],
  );
  addTearDown(container.dispose);
  await container.read(sessionProvider.future);
  return Harness(container, store, fake);
}

FakeServer defaultServer() => FakeServer()
  ..on('GET /v1/me', (o) {
    final header = o.headers['Authorization'];
    if (header == 'Bearer nvl_good') return Reply.ok(FakeServer.meJson());
    if (header == 'Bearer nvl_viewer') {
      return Reply.ok(FakeServer.meJson(role: 'viewer', name: 'Vic'));
    }
    return Reply.problem(401, 'auth.invalid_token');
  })
  ..on('POST /v1/pair/redeem', (o) {
    final code = (o.data as Map)['code'] as String;
    if (code.replaceAll('-', '').toUpperCase() == 'K7M2P9QXDT') {
      return const Reply(201, {
        'token': 'nvl_good',
        'id': 'tok-1',
        'name': 'phone',
        'role': 'editor',
        'revoked': false,
        'grants': <String, Object?>{},
        'adult_content': false,
        'adult_content_at': null,
        'agent': false,
      });
    }
    return Reply.problem(401, 'pair.invalid_code');
  });

const savedPrefs = {
  'servers.profiles':
      '[{"id":"p1","name":"Home","url":"http://novelist.test"}]',
  'servers.active': 'p1',
};

void main() {
  test(
    'with nothing saved the person is signed out and told nothing',
    () async {
      final h = await start();
      expect(h.state, isA<SignedOut>());
      expect((h.state as SignedOut).reason, SignedOutReason.none);
    },
  );

  group('signing in with a token', () {
    test('a good token signs in and is saved when asked', () async {
      final h = await start();
      await h.notifier.signInWithToken(home, ' nvl_good \n', remember: true);
      final state = h.state as SignedIn;
      expect(state.identity.name, 'Ada');
      expect(state.identity.role, Role.owner);
      expect(state.token, 'nvl_good');
      expect(await h.tokens.read('p1'), 'nvl_good');
      expect(
        h.server.requests.last.headers['Authorization'],
        'Bearer nvl_good',
      );
    });

    test('a token that cannot be stored still signs in, and says so', () async {
      final h = await start(persistent: UnwritableStore());
      await h.notifier.signInWithToken(home, 'nvl_good', remember: true);
      final state = h.state as SignedIn;
      expect(state.notSaved, isTrue);
      // The session keeps working from memory.
      h.container.invalidate(sessionProvider);
      final again = await h.container.read(sessionProvider.future);
      expect(again, isA<SignedIn>());
    });

    test('without "remember" the token is kept in memory only', () async {
      final h = await start();
      await h.notifier.signInWithToken(home, 'nvl_good', remember: false);
      expect(h.state, isA<SignedIn>());
      expect(
        await h.tokens.read('p1'),
        isNull,
        reason: 'not in persistent storage',
      );
    });

    test('a wrong token throws, and nothing is saved', () async {
      final h = await start();
      await expectLater(
        h.notifier.signInWithToken(home, 'nvl_wrong', remember: true),
        throwsA(
          isA<AppError>().having(
            (e) => e.kind,
            'kind',
            AppErrorKind.unauthenticated,
          ),
        ),
      );
      expect(h.state, isA<SignedOut>());
      expect(await h.tokens.read('p1'), isNull);
      final prefs = h.container.read(sharedPreferencesProvider);
      expect(prefs.getString('servers.profiles'), isNull);
    });

    test('a server that cannot be reached throws "unreachable"', () async {
      final h = await start(
        adapter: DeadServer(
          (o) => DioException(
            requestOptions: o,
            type: DioExceptionType.connectionError,
            error: 'refused',
          ),
        ),
      );
      await expectLater(
        h.notifier.signInWithToken(home, 'nvl_good', remember: true),
        throwsA(
          isA<AppError>().having(
            (e) => e.kind,
            'kind',
            AppErrorKind.unreachable,
          ),
        ),
      );
    });

    test('the token is never in the saved preferences', () async {
      final h = await start();
      await h.notifier.signInWithToken(home, 'nvl_good', remember: true);
      final prefs = h.container.read(sharedPreferencesProvider);
      final all = prefs.getKeys().map(prefs.get).join(' ');
      expect(all.contains('nvl_good'), isFalse);
      expect('${h.state}'.contains('nvl_good'), isFalse);
    });
  });

  group('signing in with a pairing code', () {
    test('the code is swapped for a token and used', () async {
      final h = await start();
      await h.notifier.signInWithPairingCode(
        home,
        'k7m2p-9qxdt',
        remember: true,
      );
      expect(h.state, isA<SignedIn>());
      expect(await h.tokens.read('p1'), 'nvl_good');
    });

    test('a wrong or used code is one answer', () async {
      final h = await start();
      await expectLater(
        h.notifier.signInWithPairingCode(home, 'AAAAA-AAAAA', remember: true),
        throwsA(
          isA<AppError>().having((e) => e.code, 'code', 'pair.invalid_code'),
        ),
      );
      expect(h.state, isA<SignedOut>());
    });

    test('redeeming sends no credentials of its own', () async {
      final h = await start();
      await h.notifier.signInWithPairingCode(
        home,
        'K7M2P-9QXDT',
        remember: true,
      );
      final redeem = h.server.requests.firstWhere(
        (r) => r.path == '/v1/pair/redeem',
      );
      expect(redeem.headers.containsKey('Authorization'), isFalse);
    });
  });

  group('starting the app', () {
    test('a saved good token signs in at once', () async {
      final h = await start(prefs: savedPrefs, tokens: {'p1': 'nvl_good'});
      expect(h.state, isA<SignedIn>());
      expect((h.state as SignedIn).profile.name, 'Home');
    });

    test(
      'a saved token the server refuses is forgotten, with a reason',
      () async {
        final h = await start(prefs: savedPrefs, tokens: {'p1': 'nvl_revoked'});
        final state = h.state as SignedOut;
        expect(state.reason, SignedOutReason.tokenRejected);
        expect(state.profile?.id, 'p1');
        expect(await h.tokens.read('p1'), isNull);
      },
    );

    test('an unreachable server keeps the token and says so', () async {
      final h = await start(
        prefs: savedPrefs,
        tokens: {'p1': 'nvl_good'},
        adapter: DeadServer(
          (o) => DioException(
            requestOptions: o,
            type: DioExceptionType.connectionTimeout,
          ),
        ),
      );
      final state = h.state as SignedOut;
      expect(state.reason, SignedOutReason.serverUnavailable);
      expect(state.error!.kind, AppErrorKind.timeout);
      expect(await h.tokens.read('p1'), 'nvl_good', reason: 'not thrown away');
    });

    test('a server with no saved token is just signed out', () async {
      final h = await start(prefs: savedPrefs);
      final state = h.state as SignedOut;
      expect(state.reason, SignedOutReason.none);
      expect(state.profile?.name, 'Home');
    });
  });

  group('leaving', () {
    test('signing out forgets the token on this device only', () async {
      final h = await start(prefs: savedPrefs, tokens: {'p1': 'nvl_good'});
      await h.notifier.signOut();
      expect(h.state, isA<SignedOut>());
      expect(await h.tokens.read('p1'), isNull);
      expect(
        h.server.requests.where((r) => r.method != 'GET'),
        isEmpty,
        reason: 'nothing is sent to revoke anything',
      );
    });

    test('the server refusing the token mid-session signs out', () async {
      final h = await start(prefs: savedPrefs, tokens: {'p1': 'nvl_good'});
      h.server.reply(
        'GET /v1/novels',
        Reply.problem(401, 'auth.invalid_token'),
      );
      final api = h.container.read(apiProvider)!;
      await expectLater(
        guard(() => api.client.getNovelsApi().novelsListNovels()),
        throwsA(isA<AppError>()),
      );
      await Future<void>.delayed(Duration.zero);
      final state = h.state as SignedOut;
      expect(state.reason, SignedOutReason.tokenRejected);
      expect(await h.tokens.read('p1'), isNull);
    });

    test('a 403 does not sign anyone out', () async {
      final h = await start(prefs: savedPrefs, tokens: {'p1': 'nvl_good'});
      h.server.reply('GET /v1/tokens', Reply.problem(403, 'auth.forbidden'));
      final api = h.container.read(apiProvider)!;
      await expectLater(
        guard(() => api.client.getTokensApi().tokensListTokens()),
        throwsA(
          isA<AppError>().having((e) => e.kind, 'kind', AppErrorKind.forbidden),
        ),
      );
      expect(h.state, isA<SignedIn>());
    });

    test('forgetting a server removes it and its token', () async {
      final h = await start(prefs: savedPrefs, tokens: {'p1': 'nvl_good'});
      await h.notifier.forgetServer('p1');
      expect(h.state, isA<SignedOut>());
      expect((h.state as SignedOut).profile, isNull);
      expect(await h.tokens.read('p1'), isNull);
      expect(h.container.read(profilesRepositoryProvider).all(), isEmpty);
    });
  });

  group('what a token may do', () {
    Identity id(Role role, [Map<String, Role> grants = const {}]) =>
        Identity(tokenId: 't', name: 'n', role: role, grants: grants);

    test('an owner token may do anything anywhere', () {
      final owner = id(Role.owner);
      expect(owner.can(Role.owner), isTrue);
      expect(owner.can(Role.owner, novelId: 'any'), isTrue);
    });

    test('other tokens are held to their grants', () {
      final editor = id(Role.editor, {'a': Role.editor, 'b': Role.viewer});
      expect(editor.can(Role.editor, novelId: 'a'), isTrue);
      expect(editor.can(Role.editor, novelId: 'b'), isFalse);
      expect(editor.can(Role.viewer, novelId: 'b'), isTrue);
      expect(editor.can(Role.viewer, novelId: 'c'), isFalse);
      expect(editor.can(Role.owner), isFalse);
      expect(editor.can(Role.editor), isTrue);
    });

    test('a grant cannot lift a token above its own role', () {
      final viewer = id(Role.viewer, {'a': Role.owner});
      expect(viewer.can(Role.editor, novelId: 'a'), isFalse);
      expect(viewer.can(Role.viewer, novelId: 'a'), isTrue);
    });
  });
}
