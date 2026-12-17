import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:novelist_app/core/api.dart';
import 'package:novelist_app/features/auth/session.dart';
import 'package:novelist_client/novelist_client.dart';

/// The model configuration saved on the server, and its checks. An owner
/// token only. Calls throw an `AppError`.
class ModelsRepository {
  ModelsRepository(this._api);

  final ApiConnection _api;

  AdminApi get _admin => _api.client.getAdminApi();

  Future<ModelsConfigView> read() async {
    final response = await guard(() => _admin.adminGetModelsConfig());
    return response.data!;
  }

  /// Saves [config], based on the [version] last read (0 when none is saved).
  Future<ModelsConfigView> save(ModelsConfig config, int version) async {
    final response = await guard(
      () => _admin.adminPutModelsConfig(
        ifMatch: '"$version"',
        modelsConfig: config,
      ),
    );
    return response.data!;
  }

  /// The findings for [config] (or for what is saved, if null), nothing saved.
  Future<List<IssueView>> check(ModelsConfig? config) async {
    final response = await guard(
      () => _admin.adminValidateConfig(
        validateBody: ValidateBody((b) {
          b.models = config?.toBuilder();
        }),
      ),
    );
    return response.data!.issues.toList();
  }

  /// The findings for these limits, nothing saved.
  Future<List<IssueView>> checkSystem(SystemSettings settings) async {
    final response = await guard(
      () => _admin.adminValidateConfig(
        validateBody: ValidateBody((b) {
          b.system = settings.toBuilder();
        }),
      ),
    );
    return response.data!.issues.toList();
  }

  Future<void> forgetSaved() async {
    await guard(() => _admin.adminDeleteModelsConfig());
  }

  Future<ImportView> importFile({bool overwrite = false}) async {
    final response = await guard(
      () => _admin.adminImportModels(
        importBody: ImportBody((b) => b.overwrite = overwrite),
      ),
    );
    return response.data!;
  }

  Future<SystemView> system() async {
    final response = await guard(() => _admin.adminGetSystem());
    return response.data!;
  }

  Future<SystemView> saveSystem(SystemSettings settings, int version) async {
    final response = await guard(
      () => _admin.adminPutSystem(
        ifMatch: '"$version"',
        systemSettings: settings,
      ),
    );
    return response.data!;
  }
}

final modelsRepositoryProvider = Provider<ModelsRepository?>((ref) {
  final api = ref.watch(apiProvider);
  return api == null ? null : ModelsRepository(api);
});

final modelsConfigProvider = FutureProvider.autoDispose<ModelsConfigView>((
  ref,
) async {
  final repo = ref.watch(modelsRepositoryProvider);
  if (repo == null) throw StateError('not signed in');
  return repo.read();
});

final systemProvider = FutureProvider.autoDispose<SystemView>((ref) async {
  final repo = ref.watch(modelsRepositoryProvider);
  if (repo == null) throw StateError('not signed in');
  return repo.system();
});
