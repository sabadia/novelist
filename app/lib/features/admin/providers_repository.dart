import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:novelist_app/core/api.dart';
import 'package:novelist_app/features/auth/session.dart';
import 'package:novelist_client/novelist_client.dart';

/// Provider connections and the server's secret store. An owner token only.
/// Keys go in and are never read back. Calls throw an `AppError`.
class ProvidersRepository {
  ProvidersRepository(this._api);

  final ApiConnection _api;

  AdminApi get _admin => _api.client.getAdminApi();

  Future<List<ProviderView>> list() async {
    final response = await guard(() => _admin.adminListProviders());
    return response.data!.items.toList();
  }

  /// The newest changes to the configuration, newest first.
  Future<List<AuditView>> audit() async {
    final response = await guard(() => _admin.adminListAudit(limit: 100));
    return response.data!.items.toList();
  }

  Future<SecretStoreView> secretStore() async {
    final response = await guard(() => _admin.adminSecretStoreStatus());
    return response.data!;
  }

  Future<ProviderView> create({
    required String name,
    required ProviderKind kind,
    String? baseUrl,
    String? apiKey,
  }) async {
    final response = await guard(
      () => _admin.adminCreateProvider(
        providerCreate: ProviderCreate((b) {
          b
            ..name = name
            ..provider = kind
            ..baseUrl = baseUrl
            ..apiKey = apiKey;
        }),
      ),
    );
    return response.data!;
  }

  /// Renames and re-addresses a connection, based on its [current] version.
  Future<ProviderView> update(
    ProviderView current, {
    required String name,
    required String? baseUrl,
  }) async {
    final response = await guard(
      () => _admin.adminPatchProvider(
        providerId: current.id,
        ifMatch: '"${current.version}"',
        providerPatch: ProviderPatch((b) {
          b
            ..name = name
            ..baseUrl = baseUrl;
        }),
      ),
    );
    return response.data!;
  }

  Future<void> setKey(String providerId, String apiKey) async {
    await guard(
      () => _admin.adminSetProviderKey(
        providerId: providerId,
        keyBody: KeyBody((b) => b.apiKey = apiKey),
      ),
    );
  }

  Future<void> clearKey(String providerId) async {
    await guard(() => _admin.adminClearProviderKey(providerId: providerId));
  }

  Future<void> delete(String providerId) async {
    await guard(() => _admin.adminDeleteProvider(providerId: providerId));
  }
}

final providersRepositoryProvider = Provider<ProvidersRepository?>((ref) {
  final api = ref.watch(apiProvider);
  return api == null ? null : ProvidersRepository(api);
});

final providersProvider = FutureProvider.autoDispose<List<ProviderView>>((
  ref,
) async {
  final repo = ref.watch(providersRepositoryProvider);
  if (repo == null) throw StateError('not signed in');
  return repo.list();
});

final secretStoreProvider = FutureProvider.autoDispose<SecretStoreView>((
  ref,
) async {
  final repo = ref.watch(providersRepositoryProvider);
  if (repo == null) throw StateError('not signed in');
  return repo.secretStore();
});

final auditProvider = FutureProvider.autoDispose<List<AuditView>>((ref) async {
  final repo = ref.watch(providersRepositoryProvider);
  if (repo == null) throw StateError('not signed in');
  return repo.audit();
});
