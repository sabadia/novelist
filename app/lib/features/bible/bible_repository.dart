import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:novelist_app/core/api.dart';
import 'package:novelist_app/features/auth/session.dart';
import 'package:novelist_client/novelist_client.dart';

/// The two lists that live on the novel itself.
enum BibleList { rules, arcs }

/// The story bible of a novel. Calls throw an `AppError`.
class BibleRepository {
  BibleRepository(this._api);

  final ApiConnection _api;

  BibleApi get _bible => _api.client.getBibleApi();

  /// Every character, place, item and group (all pages are read).
  Future<List<EntityView>> entities(String novelId) async {
    final found = <EntityView>[];
    String? cursor;
    do {
      final response = await guard(
        () => _bible.bibleListEntities(
          novelId: novelId,
          cursor: cursor,
          limit: 200,
        ),
      );
      final page = response.data!;
      found.addAll(page.items);
      cursor = page.nextCursor;
    } while (cursor != null);
    return found;
  }

  Future<EntityView> entity(String novelId, String entityId) async {
    final response = await guard(
      () => _bible.bibleGetEntity(novelId: novelId, entityId: entityId),
    );
    return response.data!;
  }

  Future<EntityView> create(
    String novelId, {
    required EntityKind kind,
    required String name,
    required List<String> aliases,
    required String description,
  }) async {
    final response = await guard(
      () => _bible.bibleCreateEntity(
        novelId: novelId,
        entityCreate: EntityCreate((b) {
          b
            ..kind = kind
            ..name = name
            ..description = description;
          b.aliases.replace(aliases);
        }),
      ),
    );
    return response.data!;
  }

  /// Changes an entry, based on [version] (as last read).
  Future<EntityView> update(
    String novelId,
    String entityId, {
    required int version,
    required String name,
    required List<String> aliases,
    required String description,
  }) async {
    final response = await guard(
      () => _bible.biblePatchEntity(
        novelId: novelId,
        entityId: entityId,
        ifMatch: '"$version"',
        entityPatch: EntityPatch((b) {
          b
            ..name = name
            ..description = description;
          b.aliases.replace(aliases);
        }),
      ),
    );
    return response.data!;
  }

  Future<void> delete(
    String novelId,
    String entityId, {
    required int version,
  }) async {
    await guard(
      () => _bible.bibleDeleteEntity(
        novelId: novelId,
        entityId: entityId,
        ifMatch: '"$version"',
      ),
    );
  }

  Future<ItemsView> list(String novelId, BibleList which) async {
    final response = await guard(
      () => switch (which) {
        BibleList.rules => _bible.bibleGetRules(novelId: novelId),
        BibleList.arcs => _bible.bibleGetArcs(novelId: novelId),
      },
    );
    return response.data!;
  }

  /// Replaces a list, based on the novel [version] it was read with.
  Future<ItemsView> saveList(
    String novelId,
    BibleList which, {
    required int version,
    required List<String> items,
  }) async {
    final body = Items((b) => b.items.replace(items));
    final response = await guard(
      () => switch (which) {
        BibleList.rules => _bible.biblePutRules(
          novelId: novelId,
          ifMatch: '"$version"',
          items: body,
        ),
        BibleList.arcs => _bible.biblePutArcs(
          novelId: novelId,
          ifMatch: '"$version"',
          items: body,
        ),
      },
    );
    return response.data!;
  }
}

final bibleRepositoryProvider = Provider<BibleRepository?>((ref) {
  final api = ref.watch(apiProvider);
  return api == null ? null : BibleRepository(api);
});

final entitiesProvider = FutureProvider.autoDispose
    .family<List<EntityView>, String>((ref, novelId) async {
      final repo = ref.watch(bibleRepositoryProvider);
      if (repo == null) throw StateError('not signed in');
      return repo.entities(novelId);
    });

final bibleListProvider = FutureProvider.autoDispose
    .family<ItemsView, ({String novelId, BibleList which})>((ref, key) async {
      final repo = ref.watch(bibleRepositoryProvider);
      if (repo == null) throw StateError('not signed in');
      return repo.list(key.novelId, key.which);
    });
