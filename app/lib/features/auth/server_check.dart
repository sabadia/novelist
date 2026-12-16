import 'package:dio/dio.dart';
import 'package:novelist_app/core/api.dart';
import 'package:novelist_app/core/app_error.dart';
import 'package:novelist_client/novelist_client.dart';
import 'package:pub_semver/pub_semver.dart';

/// Whether this app and a server can work together.
enum Compatibility {
  /// No version information (an older server): assume it works.
  unknown,
  ok,

  /// The server wants a newer app.
  appTooOld,

  /// The app is newer than the server knows about; it may work.
  appNewerThanServer,

  /// The server speaks a different API version.
  differentApi,
}

/// What a server said when asked who it is.
class ServerCheck {
  const ServerCheck({
    this.error,
    this.ready = false,
    this.notReadyReasons = const [],
    this.info,
    this.compatibility = Compatibility.unknown,
  });

  /// Set when the server could not be reached or is not Novelist.
  final AppError? error;

  /// `/readyz` answered 200.
  final bool ready;

  /// Why `/readyz` answered 503 (the server lists its failed checks).
  final List<String> notReadyReasons;

  final Info? info;
  final Compatibility compatibility;

  bool get reachable => error == null;

  /// Whether signing in is worth trying.
  bool get usable =>
      reachable &&
      compatibility != Compatibility.appTooOld &&
      compatibility != Compatibility.differentApi;
}

Compatibility compatibilityOf(String appVersion, Info? info) {
  if (info == null) return Compatibility.unknown;
  if (info.apiVersion != 'v1') return Compatibility.differentApi;
  final Version app;
  try {
    app = Version.parse(appVersion);
  } on FormatException {
    return Compatibility.unknown;
  }
  try {
    if (app < Version.parse(info.app.minVersion)) {
      return Compatibility.appTooOld;
    }
    final max = info.app.maxVersion;
    if (max != null && app > Version.parse(max)) {
      return Compatibility.appNewerThanServer;
    }
  } on FormatException {
    return Compatibility.unknown;
  }
  return Compatibility.ok;
}

/// Asks a server who it is, without a token.
Future<ServerCheck> checkServer(
  String baseUrl, {
  required String appVersion,
  HttpClientAdapter? adapter,
}) async {
  final api = ApiConnection(baseUrl: baseUrl, adapter: adapter);
  try {
    try {
      await guard(() => api.dio.get<Object?>('/healthz'));
    } on AppError catch (error) {
      // A server that answers /healthz with an error is not a healthy Novelist
      // (a proxy, or a different program); an answer of 404 says so plainly.
      return ServerCheck(error: error);
    }

    var ready = true;
    var reasons = <String>[];
    try {
      await guard(() => api.dio.get<Object?>('/readyz'));
    } on AppError catch (error) {
      if (error.status == 503) {
        ready = false;
        reasons = _reasons(error);
      } else {
        return ServerCheck(error: error);
      }
    }

    Info? info;
    try {
      final response = await guard(
        () => api.client.getServerApi().serverInfo(),
      );
      info = response.data;
    } on AppError catch (error) {
      // Servers older than 1.0.2 have no /v1/info: carry on without it.
      if (error.status != 404) return ServerCheck(error: error);
    }
    return ServerCheck(
      ready: ready,
      notReadyReasons: reasons,
      info: info,
      compatibility: compatibilityOf(appVersion, info),
    );
  } finally {
    api.close();
  }
}

List<String> _reasons(AppError error) {
  final checks = error.extra['checks'];
  return checks is List ? [for (final c in checks) c.toString()] : const [];
}
