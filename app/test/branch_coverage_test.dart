// A person who switched branches must never read or change the main line by
// accident. The API says which operations take a branch; every call to one of
// them has to name it.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// The generated method names of the operations with a `branch` query.
Set<String> branchCalls() {
  final spec = jsonDecode(
    File('../openapi/openapi.json').readAsStringSync(),
  ) as Map<String, Object?>;
  final found = <String>{};
  for (final item in (spec['paths']! as Map<String, Object?>).values) {
    for (final operation in (item! as Map<String, Object?>).values) {
      if (operation is! Map) continue;
      final parameters = operation['parameters'] as List<Object?>? ?? const [];
      if (parameters.any((p) => (p! as Map)['name'] == 'branch')) {
        // `jobs.start_repair` is generated as `jobsStartRepair`.
        final [tag, name] = (operation['operationId']! as String).split('.');
        found.add(
          tag +
              name
                  .split('_')
                  .map((w) => w[0].toUpperCase() + w.substring(1))
                  .join(),
        );
      }
    }
  }
  return found;
}

/// The text between a call's parentheses, which begin at [open].
String arguments(String source, int open) {
  var depth = 1;
  var at = open;
  while (depth > 0 && at < source.length) {
    if (source[at] == '(') depth++;
    if (source[at] == ')') depth--;
    at++;
  }
  return source.substring(open, at - 1);
}

void main() {
  test('every call to an operation with a branch names the branch', () {
    final operations = branchCalls();
    expect(operations.length, greaterThan(10), reason: 'the spec was read');
    final dropped = <String>[];
    var calls = 0;
    for (final file in Directory('lib').listSync(recursive: true)) {
      if (file is! File || !file.path.endsWith('.dart')) continue;
      final source = file.readAsStringSync();
      for (final operation in operations) {
        for (final call in RegExp('\\.$operation\\(').allMatches(source)) {
          calls++;
          // A class that holds the selection has to send it, not merely
          // name the parameter.
          final wanted = source.contains('Map<String, String> _branches')
              ? RegExp(r'\bbranch\s*:\s*_branches\[')
              : RegExp(r'\bbranch\s*:(?!\s*null\b)');
          if (!arguments(source, call.end).contains(wanted)) {
            dropped.add('${file.path}: $operation');
          }
        }
      }
    }
    expect(calls, greaterThan(10), reason: 'the calls were found');
    expect(dropped, isEmpty);
  });
}
