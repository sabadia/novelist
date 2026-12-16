import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:novelist_app/core/api.dart';
import 'package:novelist_app/features/auth/session.dart';
import 'package:novelist_client/novelist_client.dart';

/// The two kinds of promise a story makes to its reader.
enum StoryKind { threads, foreshadowing }

/// Plot threads and foreshadowing of a novel (on its main line). Calls throw
/// an `AppError`.
class StoryRepository {
  StoryRepository(this._api);

  final ApiConnection _api;

  StoryApi get _story => _api.client.getStoryApi();

  Future<List<ItemView>> items(String novelId, StoryKind kind) async {
    final found = <ItemView>[];
    int? cursor;
    do {
      final response = await guard(
        () => switch (kind) {
          StoryKind.threads => _story.storyListThread(
            novelId: novelId,
            cursor: cursor,
            limit: 200,
          ),
          StoryKind.foreshadowing => _story.storyListForeshadow(
            novelId: novelId,
            cursor: cursor,
            limit: 200,
          ),
        },
      );
      final page = response.data!;
      found.addAll(page.items);
      cursor = int.tryParse(page.nextCursor ?? '');
    } while (cursor != null);
    return found;
  }

  /// Adds one, opened at [opensAt] (a scene's position; 0 is from the start).
  Future<void> add(
    String novelId,
    StoryKind kind, {
    required String text,
    required int opensAt,
  }) async {
    final body = ItemCreate(
      (b) => b
        ..text = text
        ..opensAt = opensAt,
    );
    await guard(
      () => switch (kind) {
        StoryKind.threads => _story.storyCreateThread(
          novelId: novelId,
          itemCreate: body,
        ),
        StoryKind.foreshadowing => _story.storyCreateForeshadow(
          novelId: novelId,
          itemCreate: body,
        ),
      },
    );
  }

  /// Marks it dealt with in the scene at position [scene].
  Future<void> resolve(
    String novelId,
    StoryKind kind,
    String itemId, {
    required int scene,
  }) async {
    final body = Resolve((b) => b.at = scene);
    await guard(
      () => switch (kind) {
        StoryKind.threads => _story.storyResolveThread(
          novelId: novelId,
          itemId: itemId,
          resolve: body,
        ),
        StoryKind.foreshadowing => _story.storyResolveForeshadow(
          novelId: novelId,
          itemId: itemId,
          resolve: body,
        ),
      },
    );
  }

  Future<void> delete(String novelId, StoryKind kind, String itemId) async {
    await guard(
      () => switch (kind) {
        StoryKind.threads => _story.storyDeleteThread(
          novelId: novelId,
          itemId: itemId,
        ),
        StoryKind.foreshadowing => _story.storyDeleteForeshadow(
          novelId: novelId,
          itemId: itemId,
        ),
      },
    );
  }
}

final storyRepositoryProvider = Provider<StoryRepository?>((ref) {
  final api = ref.watch(apiProvider);
  return api == null ? null : StoryRepository(api);
});

final storyItemsProvider = FutureProvider.autoDispose
    .family<List<ItemView>, ({String novelId, StoryKind kind})>((
      ref,
      key,
    ) async {
      final repo = ref.watch(storyRepositoryProvider);
      if (repo == null) throw StateError('not signed in');
      return repo.items(key.novelId, key.kind);
    });
