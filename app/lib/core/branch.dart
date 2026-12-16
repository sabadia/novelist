import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Which branch of each novel the person is working on. A novel that is not in
/// the map is on its main line. Reads and writes of prose, canon, repairs,
/// jobs and exports follow it.
class SelectedBranches extends Notifier<Map<String, String>> {
  @override
  Map<String, String> build() => const {};

  /// Works on [name] of the novel; null or `main` goes back to the main line.
  void select(String novelId, String? name) {
    final next = {...state};
    if (name == null || name == 'main') {
      next.remove(novelId);
    } else {
      next[novelId] = name;
    }
    state = next;
  }
}

final selectedBranchesProvider =
    NotifierProvider<SelectedBranches, Map<String, String>>(
      SelectedBranches.new,
    );
