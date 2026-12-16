import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:novelist_app/core/app_error.dart';

DioException response(
  int status,
  Object? body, {
  Map<String, List<String>>? headers,
}) {
  final options = RequestOptions(path: '/x');
  return DioException(
    requestOptions: options,
    type: DioExceptionType.badResponse,
    response: Response(
      requestOptions: options,
      statusCode: status,
      data: body,
      headers: Headers.fromMap(headers ?? {}),
    ),
  );
}

void main() {
  test('a problem that arrives as bytes is still read', () {
    // A download asks for bytes, so its error reply comes as bytes too.
    final body = Uint8List.fromList(
      utf8.encode(
        '{"code": "export.expired", "detail": "বেশি পুরনো", "request_id": "r1"}',
      ),
    );
    final error = AppError.fromResponse(410, body, null);
    expect(error.code, 'export.expired');
    expect(error.detail, 'বেশি পুরনো');
    expect(error.requestId, 'r1');
  });

  test('bytes that are not a problem document are ignored', () {
    for (final bytes in [
      [255, 0, 1],
      utf8.encode('<html>bad gateway</html>'),
      utf8.encode('"just a string"'),
    ]) {
      final error = AppError.fromResponse(502, Uint8List.fromList(bytes), null);
      expect(error.code, isNull);
      expect(error.status, 502);
    }
  });

  group('a problem document', () {
    test('code, title, detail and request id are kept', () {
      final error = AppError.fromDio(
        response(409, {
          'code': 'novel.has_active_jobs',
          'title': 'A job is running',
          'detail': 'wait',
          'request_id': 'abc',
        }),
      );
      expect(error.kind, AppErrorKind.conflict);
      expect(error.code, 'novel.has_active_jobs');
      expect(error.title, 'A job is running');
      expect(error.requestId, 'abc');
    });

    test('every status maps to its kind', () {
      const table = {
        401: AppErrorKind.unauthenticated,
        403: AppErrorKind.forbidden,
        404: AppErrorKind.notFound,
        409: AppErrorKind.conflict,
        410: AppErrorKind.gone,
        412: AppErrorKind.stale,
        428: AppErrorKind.stale,
        422: AppErrorKind.invalid,
        429: AppErrorKind.rateLimited,
        500: AppErrorKind.server,
        503: AppErrorKind.server,
        418: AppErrorKind.unknown,
      };
      for (final entry in table.entries) {
        expect(AppError.fromDio(response(entry.key, null)).kind, entry.value);
      }
    });

    test('field problems are named by the last part of their location', () {
      final error = AppError.fromDio(
        response(422, {
          'code': 'request.invalid',
          'errors': <Object?>[
            {
              'location': ['body', 'title'],
              'type': 'string_too_long',
            },
            {
              'location': ['body', 'premise'],
              'type': 'missing',
              'message': 'required',
            },
            {'location': <Object?>[], 'type': 'odd'},
            'not a map',
          ],
        }),
      );
      expect(error.forField('title'), ['string_too_long']);
      expect(error.forField('premise'), ['required']);
      expect(error.fields.length, 3);
    });

    test('Retry-After (header or body) becomes a wait', () {
      final fromHeader = AppError.fromDio(
        response(
          429,
          {'code': 'rate.limited'},
          headers: {
            'retry-after': ['12'],
          },
        ),
      );
      expect(fromHeader.retryAfter, const Duration(seconds: 12));
      final fromBody = AppError.fromDio(
        response(429, {'code': 'rate.limited', 'retry_after_seconds': 7}),
      );
      expect(fromBody.retryAfter, const Duration(seconds: 7));
    });

    test('a body that is not a problem document does not break reading', () {
      for (final body in [null, 'plain text', 42, <Object?>[]]) {
        final error = AppError.fromDio(response(500, body));
        expect(error.kind, AppErrorKind.server);
        expect(error.code, isNull);
      }
    });

    test('the whole document is kept for the few codes that carry more', () {
      final error = AppError.fromDio(
        response(503, {
          'code': 'service.not_ready',
          'checks': ['database is not reachable'],
        }),
      );
      expect(error.extra['checks'], ['database is not reachable']);
    });
  });

  group('no answer at all', () {
    DioException transport(DioExceptionType type, [Object? cause]) =>
        DioException(
          requestOptions: RequestOptions(path: '/x'),
          type: type,
          error: cause,
        );

    test('timeouts', () {
      for (final type in [
        DioExceptionType.connectionTimeout,
        DioExceptionType.sendTimeout,
        DioExceptionType.receiveTimeout,
      ]) {
        expect(AppError.fromDio(transport(type)).kind, AppErrorKind.timeout);
      }
    });

    test('a refused connection is "unreachable"', () {
      final error = AppError.fromDio(
        transport(DioExceptionType.connectionError, 'Connection refused'),
      );
      expect(error.kind, AppErrorKind.unreachable);
    });

    test('a certificate problem is named as one', () {
      expect(
        AppError.fromDio(transport(DioExceptionType.badCertificate)).kind,
        AppErrorKind.certificate,
      );
      expect(
        AppError.fromDio(
          transport(
            DioExceptionType.unknown,
            'HandshakeException: bad certificate',
          ),
        ).kind,
        AppErrorKind.certificate,
      );
    });
  });
}
