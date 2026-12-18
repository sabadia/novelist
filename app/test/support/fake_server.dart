import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

/// One canned answer.
class Reply {
  const Reply(this.status, [this.body, this.headers = const {}]);

  final int status;
  final Object? body;
  final Map<String, String> headers;

  factory Reply.ok(Object? body) => Reply(200, body);

  factory Reply.problem(
    int status,
    String code, {
    Map<String, Object?> more = const {},
  }) => Reply(
    status,
    {
      'type': 'urn:novelist:problem:$code',
      'title': 'problem $code',
      'status': status,
      'code': code,
      'request_id': 'req-1',
      ...more,
    },
    {'content-type': 'application/problem+json'},
  );
}

/// A pretend Novelist server: answers by `METHOD /path`, and remembers what
/// it was asked so a test can check the headers it was sent.
class FakeServer implements HttpClientAdapter {
  FakeServer([Map<String, Reply Function(RequestOptions)>? routes])
    : routes = routes ?? {};

  final Map<String, Reply Function(RequestOptions)> routes;
  final List<RequestOptions> requests = [];

  FakeServer on(String route, Reply Function(RequestOptions) answer) {
    routes[route] = answer;
    return this;
  }

  FakeServer reply(String route, Reply reply) => on(route, (_) => reply);

  /// What a healthy Novelist 1.0.2 answers to the three unauthenticated calls.
  factory FakeServer.healthy({
    String version = '1.0.2',
    String minApp = '1.0.0',
    String? maxApp,
  }) => FakeServer()
    ..reply('GET /healthz', Reply.ok({'status': 'ok'}))
    ..reply('GET /readyz', Reply.ok({'status': 'ready'}))
    ..reply(
      'GET /v1/info',
      Reply.ok(infoJson(version: version, minApp: minApp, maxApp: maxApp)),
    );

  static Map<String, Object?> infoJson({
    String version = '1.0.2',
    String minApp = '1.0.0',
    String? maxApp,
    Map<String, bool> features = const {'pairing': true, 'worker_status': true},
  }) => {
    'name': 'Novelist',
    'version': version,
    'api_version': 'v1',
    'app': {'min_version': minApp, 'max_version': maxApp},
    'languages': ['en', 'bn'],
    'features': features,
    'limits': {'title': 200},
    'max_job_usd': 10000,
    'max_novel_usd': 1000000,
    'models_configured': true,
    'config_version': 0,
  };

  static Map<String, Object?> meJson({
    String role = 'owner',
    String name = 'Ada',
    Map<String, String> grants = const {},
    bool adultContent = false,
  }) => {
    'token_id': 'tok-1',
    'name': name,
    'role': role,
    'grants': grants,
    'adult_content': adultContent,
    'agent': false,
  };

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final answer = routes['${options.method} ${options.path}'];
    if (answer == null) {
      return _body(Reply.problem(404, 'storage.not_found'));
    }
    return _body(answer(options));
  }

  ResponseBody _body(Reply reply) {
    final text = reply.body == null ? '' : jsonEncode(reply.body);
    return ResponseBody.fromString(
      text,
      reply.status,
      headers: {
        Headers.contentTypeHeader: [
          reply.headers['content-type'] ?? 'application/json',
        ],
        for (final e in reply.headers.entries)
          if (e.key != 'content-type') e.key: [e.value],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

/// A server that cannot be reached.
class DeadServer implements HttpClientAdapter {
  DeadServer(this.error);

  final DioException Function(RequestOptions) error;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async => throw error(options);

  @override
  void close({bool force = false}) {}
}
