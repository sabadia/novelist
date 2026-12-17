import 'package:dio/dio.dart' show Options;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:novelist_app/core/api.dart';
import 'package:novelist_app/core/branch.dart';
import 'package:novelist_app/features/auth/session.dart';
import 'package:novelist_client/novelist_client.dart';

/// The outline and the prose of a novel, on one branch (null is the main one).
class ManuscriptRepository {
  ManuscriptRepository(this._api, this._branches);

  final ApiConnection _api;
  final Map<String, String> _branches;

  ManuscriptApi get _m => _api.client.getManuscriptApi();

  Future<Outline> outline(String novelId) async {
    final response = await guard(
      () =>
          _m.manuscriptGetOutline(novelId: novelId, branch: _branches[novelId]),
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
    int? heat,
  }) async {
    final response = await guard(
      () => _m.manuscriptCreateScene(
        novelId: novelId,
        chapterId: chapterId,
        sceneCreate: SceneCreate(
          (b) => b
            ..brief = brief
            ..heat = heat,
        ),
      ),
    );
    return response.data!;
  }

  /// Changes a scene's brief and, when [heat] or [clearHeat] is given, its
  /// heat (0 to 4). The generated client leaves out a null field, but the
  /// server clears the heat only on an explicit `null`, so that one case is
  /// sent through the client's own HTTP connection.
  Future<SceneSummary> editScene(
    String novelId,
    String sceneId, {
    required int version,
    required String brief,
    int? heat,
    bool clearHeat = false,
  }) async {
    if (clearHeat) {
      final response = await guard(
        () => _api.dio.patch<Object?>(
          '/v1/novels/$novelId/scenes/$sceneId',
          data: {'brief': brief, 'heat': null},
          queryParameters: {'branch': ?_branches[novelId]},
          options: Options(headers: {'If-Match': '"$version"'}),
        ),
      );
      return _api.client.serializers.deserializeWith(
        SceneSummary.serializer,
        response.data,
      )!;
    }
    final response = await guard(
      () => _m.manuscriptPatchScene(
        novelId: novelId,
        sceneId: sceneId,
        ifMatch: '"$version"',
        scenePatch: ScenePatch(
          (b) => b
            ..brief = brief
            ..heat = heat,
        ),
        branch: _branches[novelId],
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
        branch: _branches[novelId],
      ),
    );
    return response.data!;
  }

  /// Saves [text] as a new revision on top of [baseRevisionId] (null for a
  /// scene that has no prose yet). If the scene has moved on, this throws an
  /// [AppError] of kind `stale` whose `extra['current_revision']` is the id
  /// that is current now (or null when there is none).
  Future<RevisionView> saveText(
    String novelId,
    String sceneId, {
    required String? baseRevisionId,
    required String text,
  }) async {
    final response = await guard(
      () => _m.manuscriptPutText(
        novelId: novelId,
        sceneId: sceneId,
        ifMatch: '"${baseRevisionId ?? 'none'}"',
        proseWrite: ProseWrite((b) => b..text = text),
        branch: _branches[novelId],
      ),
    );
    return response.data!;
  }

  /// Every revision of the scene, oldest first.
  Future<List<RevisionInfo>> revisions(String novelId, String sceneId) async {
    final found = <RevisionInfo>[];
    String? cursor;
    do {
      final response = await guard(
        () => _m.manuscriptListRevisions(
          novelId: novelId,
          sceneId: sceneId,
          cursor: cursor,
          limit: 200,
          branch: _branches[novelId],
        ),
      );
      final page = response.data;
      if (page == null) break;
      found.addAll(page.items);
      cursor = page.nextCursor;
    } while (cursor != null);
    return found;
  }

  Future<RevisionView> revision(
    String novelId,
    String sceneId,
    String revisionId,
  ) async {
    final response = await guard(
      () => _m.manuscriptGetRevision(
        novelId: novelId,
        sceneId: sceneId,
        revisionId: revisionId,
        branch: _branches[novelId],
      ),
    );
    return response.data!;
  }

  /// How [revisionId] differs from the one before it (or from [against]).
  Future<DiffView> diff(
    String novelId,
    String sceneId,
    String revisionId, {
    String? against,
  }) async {
    final response = await guard(
      () => _m.manuscriptGetDiff(
        novelId: novelId,
        sceneId: sceneId,
        revisionId: revisionId,
        against: against,
      ),
    );
    return response.data!;
  }

  /// Starts the job that brings canon in line with a person's edit.
  Future<JobView> startRevise(
    String novelId,
    String sceneId, {
    String? budgetUsd,
    required String idempotencyKey,
  }) async {
    final response = await guard(
      () => _api.client.getJobsApi().jobsStartRevise(
        novelId: novelId,
        sceneId: sceneId,
        reviseRequest: ReviseRequest((b) => b..budgetUsd = budgetUsd),
        branch: _branches[novelId],
        idempotencyKey: idempotencyKey,
      ),
    );
    return response.data!;
  }
}

final manuscriptRepositoryProvider = Provider<ManuscriptRepository?>((ref) {
  final api = ref.watch(apiProvider);
  final branches = ref.watch(selectedBranchesProvider);
  return api == null ? null : ManuscriptRepository(api, branches);
});

final outlineProvider = FutureProvider.family<Outline, String>((
  ref,
  novelId,
) async {
  final repo = ref.watch(manuscriptRepositoryProvider);
  if (repo == null) throw StateError('not signed in');
  return repo.outline(novelId);
});
