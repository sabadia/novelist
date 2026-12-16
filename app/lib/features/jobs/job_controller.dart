import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:novelist_app/core/app_error.dart';
import 'package:novelist_app/core/sse/job_follower.dart';
import 'package:novelist_app/features/exports/exports_repository.dart';
import 'package:novelist_app/features/jobs/job_history.dart';
import 'package:novelist_app/features/jobs/jobs_repository.dart';
import 'package:novelist_app/features/manuscript/manuscript_repository.dart';
import 'package:novelist_app/features/manuscript/reader_page.dart';
import 'package:novelist_app/features/novels/novel_overview.dart';
import 'package:novelist_app/features/novels/novels_repository.dart';
import 'package:novelist_client/novelist_client.dart';

/// How the app is hearing about the job right now.
enum LiveState { connecting, live, reconnecting, polling, ended }

/// A job and what has happened in it so far.
class JobState {
  const JobState({
    required this.job,
    this.events = const [],
    this.live = LiveState.connecting,
    this.followError,
    this.answeredGate,
  });

  final JobView job;
  final List<JobEvent> events;
  final LiveState live;

  /// Why following stopped for good, if it did.
  final Object? followError;

  /// A gate that was answered and that the worker has not moved past yet.
  final String? answeredGate;

  JobState copyWith({
    JobView? job,
    List<JobEvent>? events,
    LiveState? live,
    Object? followError,
    String? Function()? answeredGate,
  }) => JobState(
    job: job ?? this.job,
    events: events ?? this.events,
    live: live ?? this.live,
    followError: followError ?? this.followError,
    answeredGate: answeredGate != null ? answeredGate() : this.answeredGate,
  );
}

/// Follows one job while something is looking at it, and carries out what the
/// person asks of it.
class JobController extends AsyncNotifier<JobState> {
  JobController(this.jobId);

  final String jobId;

  StreamSubscription<FollowUpdate>? _following;
  bool _reading = false;
  bool _readAgain = false;

  JobsRepository get _repo => ref.read(jobsRepositoryProvider)!;

  @override
  Future<JobState> build() async {
    final repo = ref.watch(jobsRepositoryProvider);
    if (repo == null) throw StateError('not signed in');
    ref.onDispose(() => unawaited(_following?.cancel()));
    final job = await repo.get(jobId);
    scheduleMicrotask(() {
      if (ref.mounted) _follow();
    });
    return JobState(job: job);
  }

  void _follow() {
    final current = state.value;
    if (current == null) return;
    unawaited(_following?.cancel());
    final after = current.events.isEmpty ? 0 : current.events.last.id;
    _following = _repo
        .follow(jobId, after: after)
        .listen(
          _on,
          onError: (Object error) {
            final now = state.value;
            if (now != null) {
              state = AsyncData(
                now.copyWith(live: LiveState.ended, followError: error),
              );
            }
          },
        );
  }

  void _on(FollowUpdate update) {
    final now = state.value;
    if (now == null) return;
    switch (update) {
      case EventReceived(:final event):
        state = AsyncData(
          now.copyWith(
            events: [...now.events, event],
            live: now.live == LiveState.polling
                ? LiveState.polling
                : LiveState.live,
          ),
        );
        // The ledger pauses a job without a `status` event, so both matter.
        if (event.type == 'status' || event.type == 'paused_for_budget') {
          unawaited(refresh());
        }
        if (_changesTheNovel(event.type)) _novelChanged();
        if (event.type == 'export.ready') {
          ref.invalidate(exportsProvider(now.job.novelId));
        }
      case FollowReconnecting():
        state = AsyncData(now.copyWith(live: LiveState.reconnecting));
      case FollowPolling():
        state = AsyncData(now.copyWith(live: LiveState.polling));
      case FollowEnded():
        state = AsyncData(now.copyWith(live: LiveState.ended));
        unawaited(refresh());
        _novelChanged();
    }
  }

  static bool _changesTheNovel(String type) =>
      type.startsWith('scene.') || type.startsWith('setup.');

  void _novelChanged() {
    final novelId = state.value?.job.novelId;
    if (novelId == null) return;
    ref.invalidate(outlineProvider(novelId));
    ref.invalidate(sceneTextProvider);
    ref.invalidate(novelStatsProvider(novelId));
    ref.invalidate(novelProvider(novelId));
  }

  /// Reads the job again. Calls that arrive while one is running are folded
  /// into one more read, so a replayed history does not flood the server.
  Future<void> refresh() async {
    if (_reading) {
      _readAgain = true;
      return;
    }
    _reading = true;
    try {
      do {
        _readAgain = false;
        final job = await _repo.get(jobId);
        if (!ref.mounted) return;
        final now = state.value;
        if (now == null) return;
        // The history shows each job's status.
        if (job.status != now.job.status) {
          ref.invalidate(jobHistoryProvider(job.novelId));
        }
        final moved =
            job.status != JobStatus.waitingForApproval ||
            job.waitingGate != now.answeredGate;
        state = AsyncData(
          now.copyWith(job: job, answeredGate: moved ? () => null : null),
        );
      } while (_readAgain);
    } on AppError {
      // The next event, or the person, will try again.
    } finally {
      _reading = false;
    }
  }

  Future<void> answer(String gate, {required bool approved}) async {
    await _repo.approve(jobId, gate, approved: approved);
    final now = state.value;
    if (now != null) {
      state = AsyncData(now.copyWith(answeredGate: () => gate));
    }
    await _carryOn();
  }

  Future<void> cancel() async {
    await _repo.cancel(jobId);
    await _carryOn();
  }

  Future<void> resume() async {
    await _repo.resume(jobId);
    await _carryOn();
  }

  /// Raises (or removes) the job's spending limit and lets it go on.
  Future<void> raiseBudget(String? usd) async {
    await _repo.setBudget(jobId, usd);
    await _repo.resume(jobId);
    await _carryOn();
  }

  /// After an action: read the job, and follow again if following had ended.
  Future<void> _carryOn() async {
    await refresh();
    if (!ref.mounted) return;
    final now = state.value;
    if (now != null && now.live == LiveState.ended) {
      state = AsyncData(now.copyWith(live: LiveState.connecting));
      _follow();
    }
  }
}

final jobControllerProvider = AsyncNotifierProvider.autoDispose
    .family<JobController, JobState, String>(JobController.new);
