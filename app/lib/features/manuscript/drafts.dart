import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Text typed into a scene and not yet saved, kept in memory while the app is
/// open so that moving to another scene or page does not lose it. It is never
/// written to disk: prose stays on the server.
class Draft {
  const Draft({required this.text, required this.baseRevisionId});

  final String text;

  /// The revision the text was typed on top of (null: the scene had no prose).
  final String? baseRevisionId;
}

class Drafts extends Notifier<Map<String, Draft>> {
  @override
  Map<String, Draft> build() => const {};

  void keep(String key, Draft draft) => state = {...state, key: draft};

  void drop(String key) {
    if (!state.containsKey(key)) return;
    state = {...state}..remove(key);
  }
}

final draftsProvider = NotifierProvider<Drafts, Map<String, Draft>>(Drafts.new);

/// A scene on a branch (the main one is `main`).
String draftKey(String? branch, String sceneId) =>
    '${branch ?? 'main'}|$sceneId';
