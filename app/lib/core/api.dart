import 'package:dio/dio.dart';
import 'package:novelist_app/core/app_error.dart';
import 'package:novelist_client/novelist_client.dart';

/// What a token may do. Each role includes the ones before it.
enum Role {
  viewer,
  editor,
  owner;

  bool atLeast(Role needed) => index >= needed.index;

  /// The role as the API writes it.
  NovelistDomainAuthRole get api => switch (this) {
    Role.owner => NovelistDomainAuthRole.owner,
    Role.editor => NovelistDomainAuthRole.editor,
    Role.viewer => NovelistDomainAuthRole.viewer,
  };

  static Role fromApi(NovelistDomainAuthRole role) => switch (role) {
    NovelistDomainAuthRole.owner => Role.owner,
    NovelistDomainAuthRole.editor => Role.editor,
    _ => Role.viewer,
  };
}

/// A connection to one server: the HTTP client and the generated API on top.
class ApiConnection {
  ApiConnection._(this.dio, this.client);

  /// For [baseUrl] with [token] (none for the calls that need none).
  ///
  /// [onUnauthorized] runs when the server refuses the token (401), so the app
  /// can sign out. [adapter] replaces the network, for tests.
  factory ApiConnection({
    required String baseUrl,
    String? token,
    void Function()? onUnauthorized,
    HttpClientAdapter? adapter,
  }) {
    final dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: const Duration(seconds: 10),
        sendTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        headers: {'Accept': 'application/json'},
        // Every status reaches the interceptor below, which turns an error
        // status into an AppError in one place.
        validateStatus: (status) => status != null && status < 400,
      ),
    );
    if (adapter != null) dio.httpClientAdapter = adapter;
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
        onError: (error, handler) {
          final app = AppError.fromDio(error);
          if (app.kind == AppErrorKind.unauthenticated &&
              token != null &&
              app.code == 'auth.invalid_token') {
            onUnauthorized?.call();
          }
          handler.reject(
            DioException(
              requestOptions: error.requestOptions,
              response: error.response,
              type: error.type,
              error: app,
            ),
          );
        },
      ),
    );
    return ApiConnection._(
      dio,
      NovelistClient(dio: dio, interceptors: const []),
    );
  }

  final Dio dio;
  final NovelistClient client;

  void close() => dio.close();
}

/// Runs a call and throws an [AppError] for anything that goes wrong.
Future<T> guard<T>(Future<T> Function() call) async {
  try {
    return await call();
  } on DioException catch (error) {
    final inner = error.error;
    throw inner is AppError ? inner : AppError.fromDio(error);
  }
}
