import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:novelist_app/core/api.dart';
import 'package:novelist_app/features/auth/session.dart';
import 'package:novelist_client/novelist_client.dart';

/// What a novel has spent and the settings that steer it. Calls throw an
/// `AppError`.
class SpendRepository {
  SpendRepository(this._api);

  final ApiConnection _api;

  UsageApi get _usage => _api.client.getUsageApi();

  Future<UsageView> usage(String novelId) async {
    final response = await guard(
      () => _usage.usageNovelUsage(novelId: novelId),
    );
    return response.data!;
  }

  Future<SettingsView> settings(String novelId) async {
    final response = await guard(
      () => _usage.usageGetSettings(novelId: novelId),
    );
    return response.data!;
  }

  /// Replaces the cap and the tiers, based on [version] (as last read).
  Future<SettingsView> save(
    String novelId, {
    required int version,
    required String? usdBudget,
    required Map<String, String> roleTiers,
  }) async {
    final response = await guard(
      () => _usage.usagePutSettings(
        novelId: novelId,
        ifMatch: '"$version"',
        novelSettings: NovelSettings((b) {
          b.usdBudget = usdBudget;
          b.roleTiers.replace({
            for (final entry in roleTiers.entries)
              entry.key: Tier.valueOf(entry.value),
          });
        }),
      ),
    );
    return response.data!;
  }

  Future<ModelsView> models() async {
    final response = await guard(() => _usage.usageGetModels());
    return response.data!;
  }
}

final spendRepositoryProvider = Provider<SpendRepository?>((ref) {
  final api = ref.watch(apiProvider);
  return api == null ? null : SpendRepository(api);
});

final novelUsageProvider = FutureProvider.autoDispose.family<UsageView, String>(
  (ref, novelId) async {
    final repo = ref.watch(spendRepositoryProvider);
    if (repo == null) throw StateError('not signed in');
    return repo.usage(novelId);
  },
);

final novelSettingsProvider = FutureProvider.autoDispose
    .family<SettingsView, String>((ref, novelId) async {
      final repo = ref.watch(spendRepositoryProvider);
      if (repo == null) throw StateError('not signed in');
      return repo.settings(novelId);
    });

/// The models behind each tier. Only the server's owner may ask; null for
/// anyone else, and when the server cannot say.
final tierModelsProvider = FutureProvider.autoDispose<ModelsView?>((ref) async {
  final repo = ref.watch(spendRepositoryProvider);
  final session = ref.watch(sessionProvider).value;
  if (repo == null || session is! SignedIn) return null;
  if (!session.identity.can(Role.owner)) return null;
  try {
    return await repo.models();
  } on Object {
    return null;
  }
});
