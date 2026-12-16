import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The branch of the manuscript the person is working on, or null for the
/// main one. Every read and write of prose, canon and jobs follows it.
class SelectedBranch extends Notifier<String?> {
  @override
  String? build() => null;

  void select(String? name) =>
      state = (name == null || name == 'main') ? null : name;
}

final selectedBranchProvider = NotifierProvider<SelectedBranch, String?>(
  SelectedBranch.new,
);
