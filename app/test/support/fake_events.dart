import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

/// A pretend event stream. Each connection gets the [backlog] after its
/// `Last-Event-ID`; the test then sends more with [push] and [end].
class FakeEvents {
  final List<http.BaseRequest> requests = [];
  final List<({int id, String type, Map<String, Object?> data})> backlog = [];
  final List<StreamController<List<int>>> _streams = [];

  /// The HTTP status every connection is answered with.
  int status = 200;

  /// A job that was already over when it was opened: the stream ends with this.
  String? endsWith;

  http.Client client() => MockClient.streaming((request, body) async {
    requests.add(request);
    if (status != 200) {
      return http.StreamedResponse(const Stream.empty(), status);
    }
    final after = int.tryParse(request.headers['Last-Event-ID'] ?? '') ?? 0;
    final stream = StreamController<List<int>>();
    _streams.add(stream);
    for (final event in backlog) {
      if (event.id <= after) continue;
      _send(stream, _text(event.id, event.type, event.data));
    }
    final done = endsWith;
    if (done != null) _finish(stream, done);
    return http.StreamedResponse(stream.stream, 200);
  });

  /// Sends a new event to whoever is listening, and keeps it for later.
  void push(String type, [Map<String, Object?> data = const {}]) {
    final id = backlog.isEmpty ? 1 : backlog.last.id + 1;
    backlog.add((id: id, type: type, data: data));
    for (final stream in _streams) {
      if (!stream.isClosed) _send(stream, _text(id, type, data));
    }
  }

  /// The server says the job is over and closes the stream.
  void end(String status) {
    endsWith = status;
    for (final stream in _streams) {
      if (!stream.isClosed) _finish(stream, status);
    }
  }

  static String _text(int id, String type, Map<String, Object?> data) =>
      'id: $id\nevent: $type\ndata: ${jsonEncode(data)}\n\n';

  static void _send(StreamController<List<int>> stream, String text) =>
      stream.add(utf8.encode(text));

  static void _finish(StreamController<List<int>> stream, String status) {
    _send(stream, 'event: end\ndata: ${jsonEncode({'status': status})}\n\n');
    unawaited(stream.close());
  }
}
