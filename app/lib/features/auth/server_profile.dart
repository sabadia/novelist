import 'dart:convert';

/// A server the person connects to. The token is not part of it: it lives in
/// the platform's secure storage.
class ServerProfile {
  const ServerProfile({
    required this.id,
    required this.name,
    required this.url,
  });

  final String id;
  final String name;

  /// The server's address without a trailing slash and without `/v1`.
  final String url;

  ServerProfile copyWith({String? name, String? url}) =>
      ServerProfile(id: id, name: name ?? this.name, url: url ?? this.url);

  Map<String, Object?> toJson() => {'id': id, 'name': name, 'url': url};

  static ServerProfile? fromJson(Object? json) {
    if (json is! Map) return null;
    final id = json['id'];
    final name = json['name'];
    final url = json['url'];
    if (id is! String || name is! String || url is! String) return null;
    if (id.isEmpty || normalizeServerUrl(url).uri == null) return null;
    return ServerProfile(id: id, name: name, url: url);
  }

  @override
  bool operator ==(Object other) =>
      other is ServerProfile &&
      other.id == id &&
      other.name == name &&
      other.url == url;

  @override
  int get hashCode => Object.hash(id, name, url);
}

/// The profiles in a saved list. An entry that is not a profile is skipped, so
/// a damaged file loses that entry and not the whole list.
List<ServerProfile> decodeProfiles(String? saved) {
  if (saved == null || saved.isEmpty) return const [];
  try {
    final decoded = jsonDecode(saved);
    if (decoded is! List) return const [];
    return [for (final item in decoded) ?ServerProfile.fromJson(item)];
  } on FormatException {
    return const [];
  }
}

String encodeProfiles(List<ServerProfile> profiles) =>
    jsonEncode([for (final p in profiles) p.toJson()]);

/// Why an address cannot be used.
enum ServerUrlProblem { empty, unsupportedScheme, noHost, malformed }

/// An address made fit to use, or the reason it cannot be.
class ServerUrlResult {
  const ServerUrlResult.ok(Uri this.uri, {required this.insecure})
    : problem = null;
  const ServerUrlResult.bad(ServerUrlProblem this.problem)
    : uri = null,
      insecure = false;

  final Uri? uri;
  final ServerUrlProblem? problem;

  /// Plain http to a machine that is not this one: tokens would cross the
  /// network unencrypted. Allowed, but the person is told.
  final bool insecure;

  /// The address as stored: no trailing slash.
  String? get text => uri?.toString().replaceAll(RegExp(r'/+$'), '');
}

bool _isLocal(String host) =>
    host == 'localhost' ||
    host == '127.0.0.1' ||
    host == '::1' ||
    host == '[::1]' ||
    host.endsWith('.localhost') ||
    host.endsWith('.local') ||
    RegExp(r'^(10\.|192\.168\.|172\.(1[6-9]|2\d|3[01])\.)').hasMatch(host);

/// Turns what a person typed into a server address.
///
/// - No scheme: https, or http for this machine and private networks.
/// - Only http and https are accepted.
/// - A query, a fragment and a trailing `/v1` are dropped; a path in front
///   (a reverse proxy mounting the API under `/novelist`) is kept.
ServerUrlResult normalizeServerUrl(String input) {
  final typed = input.trim();
  if (typed.isEmpty) return const ServerUrlResult.bad(ServerUrlProblem.empty);
  var text = typed;
  if (!RegExp(r'^[a-zA-Z][a-zA-Z0-9+.-]*://').hasMatch(text)) {
    final host = text.split(RegExp(r'[/:?#]')).first.toLowerCase();
    text = '${_isLocal(host) ? 'http' : 'https'}://$text';
  }
  final Uri parsed;
  try {
    parsed = Uri.parse(text);
  } on FormatException {
    return const ServerUrlResult.bad(ServerUrlProblem.malformed);
  }
  final scheme = parsed.scheme.toLowerCase();
  if (scheme != 'http' && scheme != 'https') {
    return const ServerUrlResult.bad(ServerUrlProblem.unsupportedScheme);
  }
  if (parsed.host.isEmpty) {
    return const ServerUrlResult.bad(ServerUrlProblem.noHost);
  }
  if (!RegExp(r'^[A-Za-z0-9._:\-\[\]]+$').hasMatch(parsed.host)) {
    return const ServerUrlResult.bad(ServerUrlProblem.malformed);
  }
  var path = parsed.path.replaceAll(RegExp(r'/+$'), '');
  if (path == '/v1' || path.endsWith('/v1')) {
    path = path.substring(0, path.length - 3);
  }
  final uri = Uri(
    scheme: scheme,
    host: parsed.host.toLowerCase(),
    port: parsed.hasPort ? parsed.port : null,
    path: path,
  );
  return ServerUrlResult.ok(
    uri,
    insecure: scheme == 'http' && !_isLocal(uri.host),
  );
}
