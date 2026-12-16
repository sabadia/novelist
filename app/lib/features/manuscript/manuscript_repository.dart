import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:novelist_app/core/api.dart';
import 'package:novelist_app/core/branch.dart';
import 'package:novelist_app/features/auth/session.dart';
import 'package:novelist_client/novelist_client.dart';

/// The outline and the prose of a novel, on one branch (null is the main one).
class ManuscriptRepository {
  ManuscriptRepository(this._api, this.branch);

  final ApiConnection _api;
  final String? branch;

  ManuscriptApi get _m => _api.client.getManuscriptApi();

  Future<Outline> outline(String novelId) async {
    final response = await guard(
      () => _m.manuscriptGetOutline(novelId: novelId, branch: branch),
    );
    return response.data!;
  }

  Future<ChapterView> addChapter(
    String novelId, {
    required String title,
    required String outline,
  }) async {
    final response = await guard(
      () => _m.manuscriptCreateChapter(
        novelId: novelId,
        chapterCreate: ChapterCreate(
          (b) => b
            ..title = title
            ..outline = outline,
        ),
      ),
    );
    return response.data!;
  }

  /// Changes a chapter, based on [version] (its `version` as last read).
  Future<ChapterView> editChapter(
    String novelId,
    String chapterId, {
    required int version,
    String? title,
    String? outline,
  }) async {
    final response = await guard(
      () => _m.manuscriptPatchChapter(
        novelId: novelId,
        chapterId: chapterId,
        ifMatch: '"$version"',
        chapterPatch: ChapterPatch(
          (b) => b
            ..title = title
            ..outline = outline,
        ),
      ),
    );
    return response.data!;
  }

  Future<SceneSummary> addScene(
    String novelId,
    String chapterId, {
    required String brief,
  }) async {
    final response = await guard(
      () => _m.manuscriptCreateScene(
        novelId: novelId,
        chapterId: chapterId,
        sceneCreate: SceneCreate((b) => b..brief = brief),
      ),
    );
    return response.data!;
  }

  Future<SceneSummary> editScene(
    String novelId,
    String sceneId, {
    required int version,
    required String brief,
  }) async {
    final response = await guard(
      () => _m.manuscriptPatchScene(
        novelId: novelId,
        sceneId: sceneId,
        ifMatch: '"$version"',
        scenePatch: ScenePatch((b) => b..brief = brief),
        branch: branch,
      ),
    );
    return response.data!;
  }

  /// The scene's current prose and the revision it is.
  Future<RevisionView> text(String novelId, String sceneId) async {
    final response = await guard(
      () => _m.manuscriptGetText(
        novelId: novelId,
        sceneId: sceneId,
        branch: branch,
      ),
    );
    return response.data!;
  }
}

final manuscriptRepositoryProvider = Provider<ManuscriptRepository?>((ref) {
  final api = ref.watch(apiProvider);
  final branch = ref.watch(selectedBranchProvider);
  return api == null ? null : ManuscriptRepository(api, branch);
});

final outlineProvider = FutureProvider.family<Outline, String>((
  ref,
  novelId,
) async {
  final repo = ref.watch(manuscriptRepositoryProvider);
  if (repo == null) throw StateError('not signed in');
  return repo.outline(novelId);
});
