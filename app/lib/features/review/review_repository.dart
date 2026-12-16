import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:novelist_app/core/api.dart';
import 'package:novelist_app/core/branch.dart';
import 'package:novelist_app/features/auth/session.dart';
import 'package:novelist_client/novelist_client.dart';

/// What an edit left behind and the repairs proposed for it, on one branch.
/// Calls throw an `AppError`.
class ReviewRepository {
  ReviewRepository(this._api, this._branches);

  final ApiConnection _api;
  final Map<String, String> _branches;

  Future<Impact> impact(String novelId) async {
    final response = await guard(
      () => _api.client.getImpactApi().impactGetImpact(
        novelId: novelId,
        branch: _branches[novelId],
      ),
    );
    return response.data!;
  }

  /// Says the scene was looked at and is fine.
  Future<void> dismiss(String novelId, String sceneId) async {
    await guard(
      () => _api.client.getImpactApi().impactDismiss(
        novelId: novelId,
        sceneId: sceneId,
        branch: _branches[novelId],
      ),
    );
  }

  /// Starts the job that proposes repairs for [sceneIds].
  Future<JobView> startRepair(
    String novelId, {
    required List<String> sceneIds,
    String? budgetUsd,
    required String idempotencyKey,
  }) async {
    final response = await guard(
      () => _api.client.getJobsApi().jobsStartRepair(
        novelId: novelId,
        branch: _branches[novelId],
        idempotencyKey: idempotencyKey,
        repairRequest: RepairRequest((b) {
          b.budgetUsd = budgetUsd;
          b.sceneIds.replace(sceneIds);
        }),
      ),
    );
    return response.data!;
  }

  /// Repair proposals, newest first; only the undecided ones unless [all].
  Future<List<RepairView>> repairs(String novelId, {required bool all}) async {
    final found = <RepairView>[];
    String? cursor;
    do {
      final response = await guard(
        () => _api.client.getRepairsApi().repairsListRepairs(
          novelId: novelId,
          status: all ? null : RepairStatus.proposed,
          cursor: cursor,
          limit: 200,
          branch: _branches[novelId],
        ),
      );
      final page = response.data!;
      found.addAll(page.items);
      cursor = page.nextCursor;
    } while (cursor != null);
    return found;
  }

  /// One proposal with its text and how it differs from the current one.
  Future<RepairDetail> repair(String novelId, String repairId) async {
    final response = await guard(
      () => _api.client.getRepairsApi().repairsGetRepair(
        novelId: novelId,
        repairId: repairId,
        branch: _branches[novelId],
      ),
    );
    return response.data!;
  }

  Future<void> approve(String novelId, String repairId) async {
    await guard(
      () => _api.client.getRepairsApi().repairsApprove(
        novelId: novelId,
        repairId: repairId,
        branch: _branches[novelId],
      ),
    );
  }

  Future<void> reject(String novelId, String repairId) async {
    await guard(
      () => _api.client.getRepairsApi().repairsReject(
        novelId: novelId,
        repairId: repairId,
      ),
    );
  }
}

final reviewRepositoryProvider = Provider<ReviewRepository?>((ref) {
  final api = ref.watch(apiProvider);
  final branches = ref.watch(selectedBranchesProvider);
  return api == null ? null : ReviewRepository(api, branches);
});

final impactProvider = FutureProvider.autoDispose.family<Impact, String>((
  ref,
  novelId,
) async {
  final repo = ref.watch(reviewRepositoryProvider);
  if (repo == null) throw StateError('not signed in');
  return repo.impact(novelId);
});

final repairsProvider = FutureProvider.autoDispose
    .family<List<RepairView>, ({String novelId, bool all})>((ref, key) async {
      final repo = ref.watch(reviewRepositoryProvider);
      if (repo == null) throw StateError('not signed in');
      return repo.repairs(key.novelId, all: key.all);
    });

final repairDetailProvider = FutureProvider.autoDispose
    .family<RepairDetail, ({String novelId, String id})>((ref, key) async {
      final repo = ref.watch(reviewRepositoryProvider);
      if (repo == null) throw StateError('not signed in');
      return repo.repair(key.novelId, key.id);
    });
