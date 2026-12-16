import 'package:flutter_test/flutter_test.dart';
import 'package:novelist_app/features/auth/profiles_repository.dart';
import 'package:novelist_app/features/auth/server_profile.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('a typed address', () {
    String? text(String input) => normalizeServerUrl(input).text;

    test('gets https unless it is this machine or a private network', () {
      expect(text('novelist.example'), 'https://novelist.example');
      expect(text('localhost:8000'), 'http://localhost:8000');
      expect(text('127.0.0.1:8000'), 'http://127.0.0.1:8000');
      expect(text('192.168.1.20:8000'), 'http://192.168.1.20:8000');
      expect(text('10.0.0.5'), 'http://10.0.0.5');
      expect(text('172.20.1.1'), 'http://172.20.1.1');
      expect(text('my-mac.local'), 'http://my-mac.local');
      expect(text('172.32.1.1'), 'https://172.32.1.1');
    });

    test('is tidied: case, trailing slash, /v1, query and fragment', () {
      expect(text('  HTTPS://Novelist.Example/  '), 'https://novelist.example');
      expect(text('https://novelist.example/v1'), 'https://novelist.example');
      expect(text('https://novelist.example/v1/'), 'https://novelist.example');
      expect(
        text('https://novelist.example?x=1#top'),
        'https://novelist.example',
      );
    });

    test('keeps a path the API is mounted under', () {
      expect(
        text('https://example.org/novelist'),
        'https://example.org/novelist',
      );
      expect(
        text('https://example.org/novelist/v1'),
        'https://example.org/novelist',
      );
    });

    test('keeps a port', () {
      expect(
        text('https://novelist.example:8443'),
        'https://novelist.example:8443',
      );
    });

    test('plain http to another machine is allowed but flagged', () {
      expect(normalizeServerUrl('http://novelist.example').insecure, isTrue);
      expect(normalizeServerUrl('http://localhost:8000').insecure, isFalse);
      expect(normalizeServerUrl('http://192.168.1.5').insecure, isFalse);
      expect(normalizeServerUrl('https://novelist.example').insecure, isFalse);
    });

    test('each way of being unusable says which', () {
      expect(normalizeServerUrl('').problem, ServerUrlProblem.empty);
      expect(normalizeServerUrl('   ').problem, ServerUrlProblem.empty);
      expect(
        normalizeServerUrl('ftp://host').problem,
        ServerUrlProblem.unsupportedScheme,
      );
      expect(
        normalizeServerUrl('file:///etc/passwd').problem,
        ServerUrlProblem.unsupportedScheme,
      );
      expect(normalizeServerUrl('javascript:alert(1)').problem, isNotNull);
      expect(normalizeServerUrl('https://').problem, isNotNull);
      expect(normalizeServerUrl('http://exa mple.com').problem, isNotNull);
    });
  });

  group('saved profiles', () {
    test('survive a round trip', () async {
      SharedPreferences.setMockInitialValues({});
      final repo = ProfilesRepository(await SharedPreferences.getInstance());
      const a = ServerProfile(
        id: 'a',
        name: 'Home',
        url: 'http://localhost:8000',
      );
      const b = ServerProfile(
        id: 'b',
        name: 'Work',
        url: 'https://novelist.example',
      );
      await repo.save(a);
      await repo.save(b);
      await repo.setActive('b');
      expect(repo.all(), [a, b]);
      expect(repo.active(), b);

      await repo.save(a.copyWith(name: 'Home 2'));
      expect(repo.all().first.name, 'Home 2');

      await repo.remove('b');
      expect(repo.all(), [a.copyWith(name: 'Home 2')]);
      expect(repo.active(), isNull);
    });

    test('a damaged entry is skipped and a damaged file is empty', () {
      expect(decodeProfiles('not json'), isEmpty);
      expect(decodeProfiles('{"a":1}'), isEmpty);
      expect(decodeProfiles(null), isEmpty);
      final partly = decodeProfiles(
        '[{"id":"a","name":"Home","url":"http://localhost:8000"},'
        '{"id":"","name":"x","url":"http://h"},'
        '{"id":"c","name":"y","url":"ftp://h"},'
        '{"id":"d"},"junk"]',
      );
      expect([for (final p in partly) p.id], ['a']);
    });

    test('no token is ever in what is saved', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final repo = ProfilesRepository(prefs);
      await repo.save(
        const ServerProfile(id: 'a', name: 'Home', url: 'http://h:1'),
      );
      final saved = prefs.getKeys().map(prefs.get).join(' ');
      expect(saved.contains('nvl_'), isFalse);
    });
  });
}
