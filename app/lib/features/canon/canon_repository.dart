import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:novelist_app/core/api.dart';
import 'package:novelist_app/core/app_error.dart';
import 'package:novelist_app/core/branch.dart';
import 'package:novelist_app/features/auth/session.dart';
import 'package:novelist_client/novelist_client.dart';

/// What to look for in a novel's canon. Equal filters are the same search.
class CanonFilter {
  const CanonFilter({
    this.text = '',
    this.subject,
    this.kind,
    this.status,
    this.origin,
    this.asOf,
  });

  final String text;

  /// An entry's id.
  final String? subject;
  final AssertionKind? kind;
  final AssertionStatus? status;
  final Origin? origin;

  /// Only what holds at this scene.
  final int? asOf;

  @override
  bool operator ==(Object other) =>
      other is CanonFilter &&
      other.text == text &&
      other.subject == subject &&
      other.kind == kind &&
      other.status == status &&
      other.origin == origin &&
      other.asOf == asOf;

  @override
  int get hashCode => Object.hash(text, subject, kind, status, origin, asOf);
}

/// The canon of a novel, on one branch. Calls throw an `AppError`.
class CanonRepository {
  CanonRepository(this._api, this._branches);

  final ApiConnection _api;
  final Map<String, String> _branches;

  CanonApi get _canon => _api.client.getCanonApi();

  Future<AssertionPage> search(
    String novelId,
    CanonFilter filter, {
    int? after,
  }) async {
    final response = await guard(
      () => _canon.canonSearchCanon(
        novelId: novelId,
        text: filter.text.isEmpty ? null : filter.text,
        subject: filter.subject,
        kind: filter.kind,
        status: filter.status,
        origin: filter.origin,
        asOf: filter.asOf,
        after: after,
        limit: 50,
        branch: _branches[novelId],
      ),
    );
    return response.data!;
  }

  /// One fact, with the words its evidence cites.
  Future<AssertionView> one(String novelId, String assertionId) async {
    final response = await guard(
      () => _canon.canonGetAssertion(
        novelId: novelId,
        assertionId: assertionId,
        branch: _branches[novelId],
      ),
    );
    return response.data!;
  }

  Future<void> state(
    String novelId, {
    required String subject,
    required String predicate,
    String? objectEntity,
    String? objectValue,
    required AssertionKind kind,
    required int validFrom,
    int? validTo,
    List<String>? knownTo,
  }) async {
    await guard(
      () => _canon.canonAddAssertion(
        novelId: novelId,
        branch: _branches[novelId],
        assertionCreate: AssertionCreate((b) {
          b
            ..subject = subject
            ..predicate = predicate
            ..objectEntity = objectEntity
            ..objectValue = objectValue
            ..kind = kind
            ..validFrom = validFrom
            ..validTo = validTo;
          if (knownTo != null) b.knownTo.replace(knownTo);
        }),
      ),
    );
  }

  Future<void> close(String novelId, String assertionId, int scene) async {
    await guard(
      () => _canon.canonCloseAssertion(
        novelId: novelId,
        assertionId: assertionId,
        branch: _branches[novelId],
        closeBody: CloseBody((b) => b..at = scene),
      ),
    );
  }

  Future<void> retract(String novelId, String assertionId) async {
    await guard(
      () => _canon.canonRetractAssertion(
        novelId: novelId,
        assertionId: assertionId,
        branch: _branches[novelId],
      ),
    );
  }
}

final canonRepositoryProvider = Provider<CanonRepository?>((ref) {
  final api = ref.watch(apiProvider);
  final branches = ref.watch(selectedBranchesProvider);
  return api == null ? null : CanonRepository(api, branches);
});

/// The facts found so far.
class CanonResults {
  const CanonResults({
    required this.facts,
    this.nextAfter,
    this.loadingMore = false,
    this.moreError,
  });

  final List<AssertionView> facts;

  /// Where the next page starts; null when there is no more.
  final int? nextAfter;
  final bool loadingMore;
  final AppError? moreError;
}

typedef CanonQuery = ({String novelId, CanonFilter filter});

class CanonSearch extends AsyncNotifier<CanonResults> {
  CanonSearch(this.query);

  final CanonQuery query;

  @override
  Future<CanonResults> build() async {
    final repo = ref.watch(canonRepositoryProvider);
    if (repo == null) throw StateError('not signed in');
    final page = await repo.search(query.novelId, query.filter);
    return CanonResults(facts: page.items.toList(), nextAfter: page.nextAfter);
  }

  Future<void> loadMore() async {
    final now = state.value;
    if (now == null || now.nextAfter == null || now.loadingMore) return;
    state = AsyncData(
      CanonResults(
        facts: now.facts,
        nextAfter: now.nextAfter,
        loadingMore: true,
      ),
    );
    try {
      final page = await ref
          .read(canonRepositoryProvider)!
          .search(query.novelId, query.filter, after: now.nextAfter);
      if (!ref.mounted) return;
      state = AsyncData(
        CanonResults(
          facts: [...now.facts, ...page.items],
          nextAfter: page.nextAfter,
        ),
      );
    } on AppError catch (error) {
      if (!ref.mounted) return;
      state = AsyncData(
        CanonResults(
          facts: now.facts,
          nextAfter: now.nextAfter,
          moreError: error,
        ),
      );
    }
  }
}

final canonSearchProvider = AsyncNotifierProvider.autoDispose
    .family<CanonSearch, CanonResults, CanonQuery>(CanonSearch.new);

final assertionProvider = FutureProvider.autoDispose
    .family<AssertionView, ({String novelId, String id})>((ref, key) async {
      final repo = ref.watch(canonRepositoryProvider);
      if (repo == null) throw StateError('not signed in');
      return repo.one(key.novelId, key.id);
    });
