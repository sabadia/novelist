import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:novelist_app/core/app_error.dart';
import 'package:novelist_app/features/auth/server_check.dart';
import 'package:novelist_client/novelist_client.dart';

import '../support/fake_server.dart';

Future<ServerCheck> check(HttpClientAdapter adapter, {String app = '1.0.2'}) =>
    checkServer('http://novelist.test', appVersion: app, adapter: adapter);

DioException refused(RequestOptions o) => DioException(
  requestOptions: o,
  type: DioExceptionType.connectionError,
  error: 'Connection refused',
);

void main() {
  test('a healthy server is reachable, ready and compatible', () async {
    final result = await check(FakeServer.healthy());
    expect(result.reachable && result.ready && result.usable, isTrue);
    expect(result.info!.version, '1.0.2');
    expect(result.compatibility, Compatibility.ok);
  });

  test('a server that is up but not ready says why', () async {
    final server = FakeServer.healthy()
      ..reply(
        'GET /readyz',
        Reply.problem(
          503,
          'service.not_ready',
          more: {
            'checks': ['database schema is behind the code'],
          },
        ),
      );
    final result = await check(server);
    expect(result.reachable, isTrue);
    expect(result.ready, isFalse);
    expect(result.notReadyReasons, ['database schema is behind the code']);
    expect(result.usable, isTrue);
  });

  test('nothing listening is "unreachable"', () async {
    final result = await check(DeadServer(refused));
    expect(result.error!.kind, AppErrorKind.unreachable);
    expect(result.usable, isFalse);
  });

  test('a certificate refusal is named', () async {
    final result = await check(
      DeadServer(
        (o) => DioException(
          requestOptions: o,
          type: DioExceptionType.badCertificate,
        ),
      ),
    );
    expect(result.error!.kind, AppErrorKind.certificate);
  });

  test(
    'something that is not Novelist (404 on /healthz) is an error',
    () async {
      final result = await check(FakeServer());
      expect(result.error!.kind, AppErrorKind.notFound);
    },
  );

  test(
    'a server older than 1.0.2 has no /v1/info and is still usable',
    () async {
      final server = FakeServer()
        ..reply('GET /healthz', Reply.ok({'status': 'ok'}))
        ..reply('GET /readyz', Reply.ok({'status': 'ready'}));
      final result = await check(server);
      expect(result.info, isNull);
      expect(result.compatibility, Compatibility.unknown);
      expect(result.usable, isTrue);
    },
  );

  test('the checks send no credentials', () async {
    final server = FakeServer.healthy();
    await check(server);
    expect(server.requests, hasLength(3));
    for (final request in server.requests) {
      expect(request.headers.containsKey('Authorization'), isFalse);
    }
  });

  group('compatibility', () {
    Info info({String min = '1.0.0', String? max, String api = 'v1'}) =>
        standardSerializers.deserializeWith(
          Info.serializer,
          FakeServer.infoJson(minApp: min, maxApp: max, version: '1.2.0')
            ..['api_version'] = api,
        )!;

    test('an app below the server minimum must update', () {
      expect(
        compatibilityOf('1.0.0', info(min: '1.1.0')),
        Compatibility.appTooOld,
      );
      expect(compatibilityOf('1.1.0', info(min: '1.1.0')), Compatibility.ok);
      expect(compatibilityOf('1.10.0', info(min: '1.9.0')), Compatibility.ok);
    });

    test('an app above the known maximum may still work', () {
      expect(
        compatibilityOf('2.0.0', info(max: '1.5.0')),
        Compatibility.appNewerThanServer,
      );
      expect(compatibilityOf('1.5.0', info(max: '1.5.0')), Compatibility.ok);
    });

    test('another API version is a stop', () {
      expect(
        compatibilityOf('1.0.0', info(api: 'v2')),
        Compatibility.differentApi,
      );
    });

    test('an unreadable version is not a reason to refuse', () {
      expect(compatibilityOf('dev', info()), Compatibility.unknown);
      expect(compatibilityOf('1.0.0', null), Compatibility.unknown);
    });

    test('pre-release and build suffixes compare correctly', () {
      expect(
        compatibilityOf('1.1.0-beta.1', info(min: '1.1.0')),
        Compatibility.appTooOld,
      );
      expect(compatibilityOf('1.1.0+5', info(min: '1.1.0')), Compatibility.ok);
    });
  });
}
