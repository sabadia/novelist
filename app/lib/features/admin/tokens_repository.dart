import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:novelist_app/core/api.dart';
import 'package:novelist_app/features/auth/session.dart';
import 'package:novelist_client/novelist_client.dart';

/// Who may use the server: tokens, what they reach, and one-time pairing
/// codes. An owner token only. Calls throw an `AppError`.
class TokensRepository {
  TokensRepository(this._api);

  final ApiConnection _api;

  TokensApi get _t => _api.client.getTokensApi();

  Future<List<TokenView>> list() async {
    final found = <TokenView>[];
    String? cursor;
    do {
      final response = await guard(
        () => _t.tokensListTokens(cursor: cursor, limit: 100),
      );
      final page = response.data!;
      found.addAll(page.items);
      cursor = page.nextCursor;
    } while (cursor != null);
    return found;
  }

  TokenCreate _spec(
    String name,
    Role role,
    int? expiresInDays,
    bool adultContent,
  ) => TokenCreate((b) {
    b
      ..name = name
      ..role = role.api
      ..expiresInDays = expiresInDays
      ..adultContent = adultContent;
  });

  /// A token. Its secret is in the answer and never readable again.
  Future<TokenCreated> create({
    required String name,
    required Role role,
    int? expiresInDays,
    bool adultContent = false,
  }) async {
    final response = await guard(
      () => _t.tokensCreateToken(
        tokenCreate: _spec(name, role, expiresInDays, adultContent),
      ),
    );
    return response.data!;
  }

  /// A code that works once, for ten minutes, for a device to swap for a
  /// token of this kind.
  Future<PairingCreated> pair({
    required String name,
    required Role role,
    int? expiresInDays,
    bool adultContent = false,
  }) async {
    final response = await guard(
      () => _t.tokensCreatePairing(
        tokenCreate: _spec(name, role, expiresInDays, adultContent),
      ),
    );
    return response.data!;
  }

  Future<void> revoke(String tokenId) async {
    await guard(() => _t.tokensRevokeToken(tokenId: tokenId));
  }

  Future<void> grant(String tokenId, String novelId, Role role) async {
    await guard(
      () => _t.tokensGrantNovel(
        tokenId: tokenId,
        novelId: novelId,
        grantBody: GrantBody((b) => b.role = role.api),
      ),
    );
  }

  Future<void> ungrant(String tokenId, String novelId) async {
    await guard(
      () => _t.tokensUngrantNovel(tokenId: tokenId, novelId: novelId),
    );
  }

  Future<void> setAdultContent(String tokenId, {required bool allowed}) async {
    await guard(
      () => _t.tokensSetAdultContent(
        tokenId: tokenId,
        adultContentBody: AdultContentBody((b) => b.allowed = allowed),
      ),
    );
  }
}

final tokensRepositoryProvider = Provider<TokensRepository?>((ref) {
  final api = ref.watch(apiProvider);
  return api == null ? null : TokensRepository(api);
});

final tokensProvider = FutureProvider.autoDispose<List<TokenView>>((ref) async {
  final repo = ref.watch(tokensRepositoryProvider);
  if (repo == null) throw StateError('not signed in');
  return repo.list();
});
