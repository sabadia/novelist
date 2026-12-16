import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:novelist_app/core/api.dart';
import 'package:novelist_app/core/app_error.dart';
import 'package:novelist_app/features/auth/session.dart';
import 'package:novelist_client/novelist_client.dart';

/// The branches of a novel, and comparing them. Calls throw an `AppError`.
class BranchesRepository {
  BranchesRepository(this._api);

  final ApiConnection _api;

  Future<List<BranchView>> list(String novelId) async {
    final response = await guard(
      () => _api.client.getBranchesApi().branchesListBranches(novelId: novelId),
    );
    return response.data!.items.toList();
  }

  /// Makes [name] from [from], keeping scenes up to [atScene] (all if null).
  Future<void> fork(
    String novelId, {
    required String name,
    String? from,
    int? atScene,
  }) async {
    await guard(
      () => _api.client.getBranchesApi().branchesForkBranch(
        novelId: novelId,
        branchCreate: BranchCreate(
          (b) => b
            ..name = name
            ..fromBranch = from
            ..atScene = atScene,
        ),
      ),
    );
  }

  /// A scene's prose on a branch (null: main), or empty if it has none there.
  Future<String> sceneText(
    String novelId,
    String sceneId, {
    String? branch,
  }) async {
    try {
      final response = await guard(
        () => _api.client.getManuscriptApi().manuscriptGetText(
          novelId: novelId,
          sceneId: sceneId,
          branch: branch,
        ),
      );
      return response.data!.text;
    } on AppError catch (error) {
      if (error.code == 'manuscript.no_prose') return '';
      rethrow;
    }
  }
}

final branchesRepositoryProvider = Provider<BranchesRepository?>((ref) {
  final api = ref.watch(apiProvider);
  return api == null ? null : BranchesRepository(api);
});

final branchesProvider = FutureProvider.autoDispose
    .family<List<BranchView>, String>((ref, novelId) async {
      final repo = ref.watch(branchesRepositoryProvider);
      if (repo == null) throw StateError('not signed in');
      return repo.list(novelId);
    });
