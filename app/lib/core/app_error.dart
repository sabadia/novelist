import 'dart:convert';

import 'package:dio/dio.dart';

/// What went wrong, in the terms the interface cares about. Screens show a
/// message for the [kind] and, for a few kinds, a specific action.
enum AppErrorKind {
  /// No answer: the address is wrong, the server is down, or there is no network.
  unreachable,

  /// The server did not answer in time.
  timeout,

  /// The connection was refused for its certificate.
  certificate,

  /// A browser page on https may not call an http server.
  mixedContent,

  /// 401: the token is missing, wrong, revoked or expired.
  unauthenticated,

  /// 403: the token's role is too low.
  forbidden,

  /// 404.
  notFound,

  /// 409: the request conflicts with the current state (a job is running, a
  /// name is taken, a key was reused).
  conflict,

  /// 412 or 428: the item changed since it was read.
  stale,

  /// 410: it existed and is gone (an expired export).
  gone,

  /// 422: the request is not valid; see [AppError.fields].
  invalid,

  /// 429: too many requests; see [AppError.retryAfter].
  rateLimited,

  /// 503 from `/readyz`, or any 5xx.
  server,

  /// Anything else.
  unknown,
}

/// One problem with one field of a request.
class FieldProblem {
  const FieldProblem(this.field, this.message);
  final String field;
  final String message;

  @override
  String toString() => '$field: $message';
}

/// An error from the server or the network, with the server's stable `code`
/// (for example `canon.unknown_entity`) when it sent one.
class AppError implements Exception {
  const AppError(
    this.kind, {
    this.status,
    this.code,
    this.title,
    this.detail,
    this.requestId,
    this.retryAfter,
    this.fields = const [],
    this.extra = const {},
  });

  final AppErrorKind kind;
  final int? status;

  /// The server's stable code, such as `auth.invalid_token`.
  final String? code;
  final String? title;
  final String? detail;

  /// Quote this when reporting a problem: it finds the request in the logs.
  final String? requestId;
  final Duration? retryAfter;
  final List<FieldProblem> fields;

  /// The whole problem document, for the few codes that carry more (the
  /// failed checks of a 503, the tiers of `settings.tier_unconfigured`).
  final Map<String, Object?> extra;

  /// The problems for [field], in the order the server listed them.
  List<String> forField(String field) => [
    for (final p in fields)
      if (p.field == field) p.message,
  ];

  @override
  String toString() => 'AppError($kind, status: $status, code: $code)';

  /// Reads a failed call. A body of type `application/problem+json` (the
  /// server's error format) is used when there is one.
  factory AppError.fromDio(DioException error) {
    final response = error.response;
    if (response == null) return _fromTransport(error);
    return AppError.fromResponse(
      response.statusCode ?? 0,
      response.data,
      response.headers,
    );
  }

  /// Reads a status, a body and headers, however they were obtained.
  factory AppError.fromResponse(int status, Object? body, Headers? headers) {
    final document = body is List<int> ? _decode(body) : body;
    final map = document is Map
        ? document.cast<String, Object?>()
        : const <String, Object?>{};
    final retryHeader = int.tryParse(headers?.value('retry-after') ?? '');
    final retryBody = map['retry_after_seconds'];
    final seconds =
        retryHeader ?? (retryBody is num ? retryBody.toInt() : null);
    return AppError(
      _kindOf(status),
      status: status,
      code: map['code'] as String?,
      title: map['title'] as String?,
      detail: map['detail'] as String?,
      requestId: map['request_id'] as String?,
      retryAfter: seconds == null ? null : Duration(seconds: seconds),
      fields: _fieldsOf(map['errors']),
      extra: map,
    );
  }

  /// A call that asked for bytes (a download) gets its error as bytes too.
  static Object? _decode(List<int> body) {
    try {
      return jsonDecode(utf8.decode(body));
    } on FormatException {
      return null;
    }
  }

  static AppErrorKind _kindOf(int status) => switch (status) {
    401 => AppErrorKind.unauthenticated,
    403 => AppErrorKind.forbidden,
    404 => AppErrorKind.notFound,
    409 => AppErrorKind.conflict,
    410 => AppErrorKind.gone,
    412 || 428 => AppErrorKind.stale,
    422 => AppErrorKind.invalid,
    429 => AppErrorKind.rateLimited,
    >= 500 && < 600 => AppErrorKind.server,
    _ => AppErrorKind.unknown,
  };

  static List<FieldProblem> _fieldsOf(Object? errors) {
    if (errors is! List) return const [];
    final found = <FieldProblem>[];
    for (final item in errors) {
      if (item is! Map) continue;
      final location = item['location'];
      final field = location is List && location.isNotEmpty
          ? location.last.toString()
          : '';
      final message = (item['message'] ?? item['type'] ?? 'invalid').toString();
      found.add(FieldProblem(field, message));
    }
    return found;
  }

  static AppError _fromTransport(DioException error) {
    final cause = error.error;
    final text = '$cause'.toLowerCase();
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        return const AppError(AppErrorKind.timeout);
      case DioExceptionType.badCertificate:
        return const AppError(AppErrorKind.certificate);
      case DioExceptionType.connectionError:
      case DioExceptionType.unknown:
        if (text.contains('handshake') || text.contains('certificate')) {
          return const AppError(AppErrorKind.certificate);
        }
        if (text.contains('mixed content')) {
          return const AppError(AppErrorKind.mixedContent);
        }
        return const AppError(AppErrorKind.unreachable);
      case DioExceptionType.cancel:
        return const AppError(AppErrorKind.unknown, title: 'cancelled');
      case DioExceptionType.badResponse:
        return const AppError(AppErrorKind.unknown);
    }
  }
}
