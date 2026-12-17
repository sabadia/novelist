import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:novelist_app/core/api.dart';
import 'package:novelist_app/core/sse/job_follower.dart';
import 'package:novelist_app/core/sse/streaming_client.dart';
import 'package:novelist_app/features/auth/session.dart';
import 'package:novelist_client/novelist_client.dart';

/// Makes the HTTP client a job's event stream is read with. Tests replace it.
final streamingClientProvider = Provider<http.Client Function()>(
  (ref) => createStreamingClient,
);

/// How much a generate job checks in with a person.
enum GenerateMode { autonomous, gated, cowrite }

/// When a gated job stops.
enum PauseAfter { scene, chapter }

/// Starts, watches and steers jobs. Every call throws an `AppError`.
class JobsRepository {
  JobsRepository(this._api, this._baseUrl, this._token, this._newClient);

  final ApiConnection _api;
  final String _baseUrl;
  final String _token;
  final http.Client Function() _newClient;

  JobsApi get _jobs => _api.client.getJobsApi();

  Future<JobView> startSetup(
    String novelId, {
    required String brief,
    required int chapters,
    required int scenesPerChapter,
    required bool gateBible,
    required bool gateOutline,
    String? budgetUsd,
    required String idempotencyKey,
  }) async {
    final response = await guard(
      () => _jobs.jobsStartSetup(
        novelId: novelId,
        idempotencyKey: idempotencyKey,
        setupRequest: SetupRequest(
          (b) => b
            ..brief = brief
            ..chapters = chapters
            ..scenesPerChapter = scenesPerChapter
            ..gateBible = gateBible
            ..gateOutline = gateOutline
            ..budgetUsd = budgetUsd,
        ),
      ),
    );
    return response.data!;
  }

  /// Writes the scenes of [chapters] (their numbers), or of every chapter.
  Future<JobView> startGenerate(
    String novelId, {
    List<int>? chapters,
    required GenerateMode mode,
    Set<PauseAfter> pauses = const {},
    required bool forceEditor,
    String? budgetUsd,
    String? branch,
    required String idempotencyKey,
  }) async {
    final response = await guard(
      () => _jobs.jobsStartGenerate(
        novelId: novelId,
        branch: branch,
        idempotencyKey: idempotencyKey,
        generateRequest: GenerateRequest((b) {
          b
            ..mode = switch (mode) {
              GenerateMode.autonomous => GenerateRequestModeEnum.autonomous,
              GenerateMode.gated => GenerateRequestModeEnum.gated,
              GenerateMode.cowrite => GenerateRequestModeEnum.cowrite,
            }
            ..forceEditor = forceEditor
            ..budgetUsd = budgetUsd;
          if (chapters != null) b.chapters.replace(chapters);
          // Pauses mean something only for a gated job.
          b.gates.replace([
            if (mode == GenerateMode.gated) ...[
              if (pauses.contains(PauseAfter.scene))
                GenerateRequestGatesEnum.scene,
              if (pauses.contains(PauseAfter.chapter))
                GenerateRequestGatesEnum.chapter,
            ],
          ]);
        }),
      ),
    );
    return response.data!;
  }

  Future<JobView> get(String jobId) async {
    final response = await guard(() => _jobs.jobsGetJob(jobId: jobId));
    return response.data!;
  }

  /// The events after [after], for when the stream cannot be read.
  Future<JobEventsPage> events(String jobId, int after) async {
    final response = await guard(
      () => _jobs.jobsListEvents(jobId: jobId, after: after, limit: 500),
    );
    final page = response.data!;
    return JobEventsPage(
      items: [
        for (final e in page.items)
          JobEvent(
            id: e.id,
            type: e.type,
            data: {for (final d in e.data.entries) d.key: d.value?.value},
          ),
      ],
      cursor: page.cursor,
      status: page.status.name,
    );
  }

  /// Every event after [after], live, until the job is over.
  Stream<FollowUpdate> follow(String jobId, {int after = 0}) async* {
    final client = _newClient();
    final base = _baseUrl.endsWith('/')
        ? _baseUrl.substring(0, _baseUrl.length - 1)
        : _baseUrl;
    try {
      yield* JobFollower(
        client: client,
        streamUri: Uri.parse(
          '$base/v1/jobs/${Uri.encodeComponent(jobId)}/events/stream',
        ),
        headers: {'Authorization': 'Bearer $_token'},
        poll: (cursor) => events(jobId, cursor),
      ).follow(after: after);
    } finally {
      client.close();
    }
  }

  /// Answers the gate the job is waiting at.
  Future<void> approve(
    String jobId,
    String gate, {
    required bool approved,
  }) async {
    await guard(
      () => _jobs.jobsApproveJob(
        jobId: jobId,
        approval: Approval(
          (b) => b
            ..gate = gate
            ..approved = approved,
        ),
      ),
    );
  }

  Future<void> cancel(String jobId) async {
    await guard(() => _jobs.jobsCancelJob(jobId: jobId));
  }

  Future<void> resume(String jobId) async {
    await guard(() => _jobs.jobsResumeJob(jobId: jobId));
  }

  Future<void> setBudget(String jobId, String? usd) async {
    await guard(
      () => _jobs.jobsSetBudget(
        jobId: jobId,
        budgetBody: BudgetBody((b) => b..usd = usd),
      ),
    );
  }

  Future<UsageView> usage(String jobId) async {
    final response = await guard(
      () => _api.client.getUsageApi().usageJobUsage(jobId: jobId),
    );
    return response.data!;
  }
}

final jobsRepositoryProvider = Provider<JobsRepository?>((ref) {
  final api = ref.watch(apiProvider);
  final session = ref.watch(sessionProvider).value;
  if (api == null || session is! SignedIn) return null;
  return JobsRepository(
    api,
    session.profile.url,
    session.token,
    ref.watch(streamingClientProvider),
  );
});

/// The workers, and how many jobs wait. Only an owner may ask; for anyone else,
/// and when the server cannot say, this is null.
final workerStatusProvider = FutureProvider.autoDispose<WorkerStatus?>((
  ref,
) async {
  final api = ref.watch(apiProvider);
  final session = ref.watch(sessionProvider).value;
  if (api == null || session is! SignedIn) return null;
  if (!session.identity.can(Role.owner)) return null;
  try {
    final response = await guard(
      () => api.client.getServerApi().serverWorkerStatus(),
    );
    return response.data;
  } on Object {
    return null;
  }
});

/// Whether a worker is there to run jobs: null when the server cannot say.
final workerAliveProvider = Provider.autoDispose<AsyncValue<bool?>>(
  (ref) => ref.watch(workerStatusProvider).whenData((s) => s?.alive),
);
