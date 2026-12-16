import 'package:novelist_client/novelist_client.dart';

/// The sizes the server accepts, so a form can say "too long" before sending.
/// The numbers come from `/v1/info`; these defaults match the server's own and
/// stand in for a server older than 1.0.2 that does not report them.
class Limits {
  const Limits(this._values);

  factory Limits.fromInfo(Info? info) {
    if (info == null) return const Limits({});
    return Limits({for (final e in info.limits.entries) e.key: e.value});
  }

  final Map<String, int> _values;

  static const _defaults = <String, int>{
    'title': 200,
    'premise': 20000,
    'style_guide': 20000,
    'chapter_outline': 20000,
    'scene_brief': 20000,
    'job_brief': 20000,
    'rule': 2000,
    'rules_per_novel': 200,
    'arcs_per_novel': 200,
    'entity_name': 200,
    'entity_description': 5000,
    'aliases_per_entity': 50,
    'thread_text': 2000,
    'foreshadowing_text': 2000,
    'token_name': 80,
    'grants_per_token': 200,
    'prose': 200000,
    'chapters_per_job': 1000,
    'scenes_per_repair': 500,
  };

  /// The limit named [key], from the server or else the default.
  int operator [](String key) => _values[key] ?? _defaults[key] ?? 1 << 30;
}
