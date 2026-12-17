import 'fake_server.dart';

Map<String, Object?> novelJson({
  String id = '11111111-1111-4111-8111-111111111111',
  String title = 'The Lighthouse',
  String language = 'en',
  String premise = 'A keeper, a ferry and a curfew.',
  String styleGuide = 'Close third person, past tense.',
  int version = 3,
  Map<String, Object?>? content,
}) => {
  'id': id,
  'title': title,
  'language': language,
  'premise': premise,
  'style_guide': styleGuide,
  'world_rules': <String>[],
  'arcs': <String>[],
  'content': content ?? contentJson(),
  'version': version,
};

/// An ordinary novel's content profile: literary, general, no lanes.
Map<String, Object?> contentJson() => {
  'genre': 'literary',
  'rating': 'general',
  'form': 'novel',
  'lanes': <String>[],
  'dialogue_format': 'quoted',
  'min_age': 18,
};

Map<String, Object?> page(List<Map<String, Object?>> items) => {
  'items': items,
  'next_cursor': null,
};

Map<String, Object?> sceneJson(
  int ordinal, {
  bool written = true,
  bool stale = false,
  int? heat,
}) => {
  'id': '22222222-2222-4222-8222-22222222222$ordinal',
  'chapter_id': '33333333-3333-4333-8333-333333333331',
  'ordinal': ordinal + 1, // the server numbers from one
  'brief': 'brief $ordinal',
  'revision_id': written ? '44444444-4444-4444-8444-44444444444$ordinal' : null,
  'stale': stale,
  'heat': heat,
  'version': 1,
};

Map<String, Object?> outlineJson({
  int written = 3,
  int unwritten = 1,
  int stale = 1,
  int? heat,
}) {
  final scenes = <Map<String, Object?>>[
    for (var i = 0; i < written; i++)
      sceneJson(i, stale: i < stale, heat: heat),
    for (var i = 0; i < unwritten; i++) sceneJson(written + i, written: false),
  ];
  return {
    'chapters': [
      {
        'id': '33333333-3333-4333-8333-333333333331',
        'ordinal': 1,
        'title': 'One',
        'outline': 'The ferry arrives.',
        'summary': '',
        'summary_stale': false,
        'version': 1,
        'scenes': scenes,
      },
    ],
  };
}

Map<String, Object?> usageJson({
  int words = 12345,
  String total = '0.420000',
  String? budget,
  String? remaining,
}) => {
  'settled_usd': total,
  'in_flight_usd': '0',
  'unresolved_usd': '0',
  'total_usd': total,
  'budget_usd': budget,
  'remaining_usd': remaining,
  'words': words,
  'usd_per_thousand_words': '0.034000',
  'roles': <Object?>[],
};

Map<String, Object?> jobJson(
  String status, {
  String kind = 'generate',
  String? gate,
  String? errorCode,
}) => {
  'id': '55555555-5555-4555-8555-555555555555',
  'novel_id': '11111111-1111-4111-8111-111111111111',
  'kind': kind,
  'status': status,
  'created_at': '2026-12-16T10:00:00Z',
  'finished_at': null,
  'error_code': errorCode,
  'waiting_gate': gate,
};

const novelId = '11111111-1111-4111-8111-111111111111';

/// A server with one novel, its outline, usage and no jobs, for the role given.
FakeServer novelServer({
  String role = 'owner',
  List<Map<String, Object?>> novels = const [],
  List<Map<String, Object?>> jobs = const [],
  Map<String, Object?>? usage,
  Map<String, Object?>? outline,
  Map<String, Object?>? novel,
  Map<String, String> grants = const {},
  bool empty = false,
}) {
  final list = empty
      ? <Map<String, Object?>>[]
      : (novels.isEmpty ? [novel ?? novelJson()] : novels);
  return FakeServer.healthy()
    ..on(
      'GET /v1/me',
      (o) => Reply.ok(FakeServer.meJson(role: role, grants: grants)),
    )
    ..reply('GET /v1/novels', Reply.ok(page(list)))
    ..reply('GET /v1/novels/$novelId', Reply.ok(novel ?? novelJson()))
    ..reply(
      'GET /v1/novels/$novelId/outline',
      Reply.ok(outline ?? outlineJson()),
    )
    ..on(
      'GET /v1/novels/$novelId/usage',
      // As the server does: spending is for editors.
      (o) => role == 'viewer' && !grants.containsValue('editor')
          ? Reply.problem(403, 'auth.forbidden')
          : Reply.ok(usage ?? usageJson()),
    )
    ..reply('GET /v1/novels/$novelId/jobs', Reply.ok(page(jobs)));
}

const chapterId = '33333333-3333-4333-8333-333333333331';

String sceneId(int i) => '22222222-2222-4222-8222-22222222222$i';

Map<String, Object?> revisionJson(
  int scene, {
  String text = 'First paragraph.\n\nSecond paragraph.',
  int words = 4,
  String language = 'en',
}) => {
  'id': '44444444-4444-4444-8444-44444444444$scene',
  'scene_id': sceneId(scene),
  'author': 'model',
  'is_head': true,
  'job_id': null,
  'language': language,
  'parent_id': null,
  'step': 0,
  'text': text,
  'words': words,
};

/// A chapter structure with [written] written scenes and the rest not.
Map<String, Object?> chapterJson({
  required int ordinal,
  String title = 'One',
  String outline = 'The ferry arrives.',
  List<Map<String, Object?>> scenes = const [],
  bool summaryStale = false,
  int version = 1,
  String? id,
}) => {
  'id': id ?? '33333333-3333-4333-8333-33333333333$ordinal',
  'ordinal': ordinal + 1,
  'title': title,
  'outline': outline,
  'summary': '',
  'summary_stale': summaryStale,
  'version': version,
  'scenes': scenes,
};

Map<String, Object?> revisionInfoJson(
  int scene,
  int step, {
  String? parent,
  String author = 'model',
  bool head = false,
  int words = 10,
}) => {
  'id': revisionId(scene, step),
  'scene_id': sceneId(scene),
  'parent_id': parent,
  'author': author,
  'job_id': null,
  'step': step,
  'words': words,
  'is_head': head,
};

String revisionId(int scene, int step) =>
    '44444444-4444-4444-8444-4444444444$scene$step';

const jobId = '55555555-5555-4555-8555-555555555555';

Map<String, Object?> jobUsageJson({String total = '0.120000'}) =>
    usageJson(total: total, words: 0)..['usd_per_thousand_words'] = null;

/// An explicit novel's content profile.
Map<String, Object?> explicitContentJson({
  List<String> lanes = const ['household'],
  int minAge = 21,
}) => {
  'genre': 'erotica',
  'rating': 'explicit',
  'form': 'serial',
  'lanes': lanes,
  'dialogue_format': 'quoted',
  'min_age': minAge,
};
