import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:novelist_app/core/api.dart';
import 'package:novelist_app/core/branch.dart';
import 'package:novelist_app/features/auth/session.dart';
import 'package:novelist_app/features/novels/limits.dart';
import 'package:novelist_client/novelist_client.dart';

/// Reads and changes novels through the API. Every call throws an `AppError`.
class NovelsRepository {
  NovelsRepository(this._api, [this._branches = const {}]);

  final Map<String, String> _branches;

  final ApiConnection _api;

  /// Every novel the token can reach (a person has a handful, so all pages are read).
  Future<List<NovelView>> list() async {
    final found = <NovelView>[];
    String? cursor;
    do {
      final response = await guard(
        () => _api.client.getNovelsApi().novelsListNovels(
          cursor: cursor,
          limit: 200,
        ),
      );
      final page = response.data;
      if (page == null) break;
      found.addAll(page.items);
      cursor = page.nextCursor;
    } while (cursor != null);
    return found;
  }

  Future<NovelView> get(String id) async {
    final response = await guard(
      () => _api.client.getNovelsApi().novelsGetNovel(novelId: id),
    );
    return response.data!;
  }

  Future<NovelView> create({
    required String title,
    required String language,
    required String premise,
    required String styleGuide,
    ContentProfile? content,
  }) async {
    final response = await guard(
      () => _api.client.getNovelsApi().novelsCreateNovel(
        novelCreate: NovelCreate(
          (b) => b
            ..title = title
            ..language = language == 'bn'
                ? NovelCreateLanguageEnum.bn
                : NovelCreateLanguageEnum.en
            ..premise = premise
            ..styleGuide = styleGuide
            ..content = content?.toBuilder(),
        ),
      ),
    );
    return response.data!;
  }

  /// Changes the brief, based on [version] (the novel's `version` as last
  /// read). A novel someone else changed since then is refused as stale.
  Future<NovelView> updateBrief(
    String id, {
    required int version,
    String? title,
    String? premise,
    String? styleGuide,
    ContentProfile? content,
  }) async {
    final response = await guard(
      () => _api.client.getNovelsApi().novelsPatchNovel(
        novelId: id,
        ifMatch: '"$version"',
        novelPatch: NovelPatch(
          (b) => b
            ..title = title
            ..premise = premise
            ..styleGuide = styleGuide
            ..content = content?.toBuilder(),
        ),
      ),
    );
    return response.data!;
  }

  Future<void> delete(String id) async {
    await guard(
      () => _api.client.getNovelsApi().novelsDeleteNovel(novelId: id),
    );
  }

  Future<Outline> outline(String id) async {
    final response = await guard(
      () => _api.client.getManuscriptApi().manuscriptGetOutline(
        novelId: id,
        branch: _branches[id],
      ),
    );
    return response.data!;
  }

  Future<UsageView> usage(String id) async {
    final response = await guard(
      () => _api.client.getUsageApi().usageNovelUsage(novelId: id),
    );
    return response.data!;
  }

  /// The most recent jobs of a novel, newest first.
  Future<List<JobView>> recentJobs(String id, {int limit = 20}) async {
    final response = await guard(
      () => _api.client.getJobsApi().jobsListJobs(novelId: id, limit: limit),
    );
    return response.data?.items.toList() ?? const [];
  }
}

final novelsRepositoryProvider = Provider<NovelsRepository?>((ref) {
  final api = ref.watch(apiProvider);
  return api == null
      ? null
      : NovelsRepository(api, ref.watch(selectedBranchesProvider));
});

final novelsProvider = FutureProvider<List<NovelView>>((ref) async {
  final repo = ref.watch(novelsRepositoryProvider);
  return repo == null ? const [] : repo.list();
});

final novelProvider = FutureProvider.family<NovelView, String>((ref, id) async {
  final repo = ref.watch(novelsRepositoryProvider);
  if (repo == null) throw StateError('not signed in');
  return repo.get(id);
});

/// What the server says it can do; null for a server that has no `/v1/info`.
final serverInfoProvider = FutureProvider<Info?>((ref) async {
  final api = ref.watch(apiProvider);
  if (api == null) return null;
  try {
    final response = await guard(() => api.client.getServerApi().serverInfo());
    return response.data;
  } on Object {
    return null;
  }
});

final limitsProvider = Provider<Limits>(
  (ref) => Limits.fromInfo(ref.watch(serverInfoProvider).value),
);
