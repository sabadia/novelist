import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:novelist_app/feature_map.dart';

Set<String> apiOperations() {
  final spec = jsonDecode(
    File('../openapi/openapi.json').readAsStringSync(),
  ) as Map<String, Object?>;
  final found = <String>{};
  for (final item in (spec['paths']! as Map<String, Object?>).values) {
    for (final entry in (item! as Map<String, Object?>).entries) {
      if (const {'get', 'post', 'put', 'patch', 'delete'}.contains(entry.key)) {
        found.add(
          (entry.value! as Map<String, Object?>)['operationId']! as String,
        );
      }
    }
  }
  return found;
}

void main() {
  final operations = apiOperations();

  test('every API operation has a place in the app', () {
    expect(
      operations.difference(featureMap.keys.toSet()),
      isEmpty,
      reason: 'add these to lib/feature_map.dart (and to the app)',
    );
  });

  test('the map names no operation the API no longer has', () {
    expect(featureMap.keys.toSet().difference(operations), isEmpty);
  });

  test('every entry names an area and a tracked issue', () {
    for (final entry in featureMap.entries) {
      expect(entry.value.area.trim(), isNotEmpty, reason: entry.key);
      expect(entry.value.issue, greaterThan(0), reason: entry.key);
    }
  });

  test('a built feature points at code that exists', () {
    for (final entry in featureMap.entries) {
      if (entry.value.status != FeatureStatus.built) continue;
      final file = entry.value.file;
      expect(
        file,
        isNotNull,
        reason: '${entry.key} is built but names no file',
      );
      expect(File(file!).existsSync(), isTrue, reason: '${entry.key}: $file');
    }
  });

  test('a planned feature, or one for agents, names no file', () {
    for (final entry in featureMap.entries) {
      if (entry.value.status != FeatureStatus.built) {
        expect(entry.value.file, isNull, reason: entry.key);
      }
    }
  });

  test(
    'at release, nothing is still planned',
    () {
      final waiting = [
        for (final e in featureMap.entries)
          if (e.value.status == FeatureStatus.planned) e.key,
      ];
      expect(waiting, isEmpty);
    },
    skip: Platform.environment['NOVELIST_APP_RELEASE_CHECK'] == null
        ? 'run with NOVELIST_APP_RELEASE_CHECK=1 when releasing'
        : false,
  );
}
