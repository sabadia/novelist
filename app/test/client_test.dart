import 'package:flutter_test/flutter_test.dart';
import 'package:novelist_client/novelist_client.dart';

void main() {
  test('the generated client is wired in and decodes a server answer', () {
    final serializers = standardSerializers;
    final info = serializers.deserializeWith(Info.serializer, {
      'name': 'Novelist',
      'version': '1.0.2',
      'api_version': 'v1',
      'app': {'min_version': '1.0.0', 'max_version': null},
      'languages': ['en', 'bn'],
      'features': {'pairing': true},
      'limits': {'title': 200},
      'max_job_usd': 10000,
      'max_novel_usd': 1000000,
      'models_configured': null,
      'config_version': 0,
    });
    expect(info, isNotNull);
    expect(info!.apiVersion, 'v1');
    expect(info.languages.toList(), ['en', 'bn']);
    expect(info.features['pairing'], isTrue);
  });
}
