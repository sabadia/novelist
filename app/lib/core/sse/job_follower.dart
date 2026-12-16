import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:novelist_app/core/sse/sse_parser.dart';

/// One event of a job: a number that only grows, a type such as
/// `scene.committed`, and counts and identifiers (never prose).
class JobEvent {
  const JobEvent({required this.id, required this.type, required this.data});

  final int id;
  final String type;
  final Map<String, Object?> data;

  @override
  String toString() => 'JobEvent($id, $type)';
}

/// A page of events from the polling endpoint.
class JobEventsPage {
  const JobEventsPage({
    required this.items,
    required this.cursor,
    required this.status,
  });

  final List<JobEvent> items;
  final int cursor;
  final String status;
}

/// What a follower reports.
sealed class FollowUpdate {
  const FollowUpdate();
}

/// A new event, in order and never twice.
class EventReceived extends FollowUpdate {
  const EventReceived(this.event);
  final JobEvent event;
}

/// The job reached a state with nothing more to follow.
class FollowEnded extends FollowUpdate {
  const FollowEnded(this.status);
  final String status;
}

/// The connection dropped and the follower is trying again.
class FollowReconnecting extends FollowUpdate {
  const FollowReconnecting(this.attempt, this.reason);
  final int attempt;
  final String reason;
}

/// Streaming did not work, so the follower now asks for events every so often.
class FollowPolling extends FollowUpdate {
  const FollowPolling();
}

/// An answer the follower must not retry: the token is wrong or revoked, the
/// job is not there, or the id is malformed.
class FollowRefused implements Exception {
  const FollowRefused(this.statusCode);
  final int statusCode;

  @override
  String toString() => 'FollowRefused($statusCode)';
}

/// Job states after which no more events come.
const finishedStatuses = {'succeeded', 'failed', 'cancelled'};

typedef Poller = Future<JobEventsPage> Function(int after);

/// Follows a job's events: by server-sent events while that works (picking up
/// where it left off after a drop, with `Last-Event-ID`), and by asking for
/// pages of events if it keeps failing.
class JobFollower {
  JobFollower({
    required this.client,
    required this.streamUri,
    required this.headers,
    required this.poll,
    this.maxStreamFailures = 3,
    this.pollInterval = const Duration(seconds: 2),
    this.backoff = _defaultBackoff,
    this.reconnectDelay = const Duration(milliseconds: 250),
    this.connectTimeout = const Duration(seconds: 20),
  });

  /// The client the stream is read with. It must deliver the body as it
  /// arrives (see `createStreamingClient`).
  final http.Client client;

  /// `…/v1/jobs/{id}/events/stream` without a query.
  final Uri streamUri;

  /// Carries `Authorization`. The follower adds `Accept` and `Last-Event-ID`.
  final Map<String, String> headers;

  /// `GET …/events?after=N`.
  final Poller poll;

  final int maxStreamFailures;
  final Duration pollInterval;
  final Duration Function(int attempt) backoff;

  /// The pause before opening a stream again after a clean close, so a server
  /// that closes at once cannot make the app spin.
  final Duration reconnectDelay;
  final Duration connectTimeout;

  static Duration _defaultBackoff(int attempt) =>
      Duration(milliseconds: 500 * (1 << (attempt - 1).clamp(0, 5)));

  /// Events after [after], until the job finishes or the caller stops
  /// listening. Throws [FollowRefused] for a refusal that retrying cannot fix.
  Stream<FollowUpdate> follow({int after = 0}) async* {
    var cursor = after;
    var failures = 0;
    while (failures < maxStreamFailures) {
      try {
        final response = await _open(cursor);
        var sawAnything = false;
        await for (final sse in parseSse(response.stream)) {
          sawAnything = true;
          if (sse.event == 'end') {
            yield FollowEnded(_statusOf(sse.data));
            return;
          }
          final event = _eventOf(sse);
          if (event == null || event.id <= cursor) continue;
          cursor = event.id;
          yield EventReceived(event);
        }
        // The server closes a stream after an hour, or the network dropped it
        // quietly: not a failure, carry on from the last event.
        if (sawAnything) {
          failures = 0;
          await Future<void>.delayed(reconnectDelay);
        } else {
          failures++;
          yield FollowReconnecting(failures, 'the stream closed at once');
          await Future<void>.delayed(backoff(failures));
        }
      } on FollowRefused {
        rethrow;
      } on Object catch (error) {
        failures++;
        yield FollowReconnecting(failures, error.runtimeType.toString());
        if (failures < maxStreamFailures) {
          await Future<void>.delayed(backoff(failures));
        }
      }
    }
    yield const FollowPolling();
    yield* _polling(cursor);
  }

  Future<http.StreamedResponse> _open(int cursor) async {
    final request =
        http.Request(
            'GET',
            streamUri.replace(
              queryParameters: {
                ...streamUri.queryParameters,
                if (cursor > 0) 'after': '$cursor',
              },
            ),
          )
          ..headers.addAll(headers)
          ..headers['Accept'] = 'text/event-stream'
          ..headers['Cache-Control'] = 'no-cache';
    if (cursor > 0) request.headers['Last-Event-ID'] = '$cursor';
    final response = await client.send(request).timeout(connectTimeout);
    final code = response.statusCode;
    if (code == 401 || code == 403 || code == 404 || code == 422) {
      unawaited(response.stream.drain<void>());
      throw FollowRefused(code);
    }
    if (code != 200) {
      unawaited(response.stream.drain<void>());
      throw http.ClientException('unexpected status $code', streamUri);
    }
    return response;
  }

  Stream<FollowUpdate> _polling(int start) async* {
    var cursor = start;
    while (true) {
      final page = await poll(cursor);
      var fresh = 0;
      for (final event in page.items) {
        if (event.id <= cursor) continue;
        cursor = event.id;
        fresh++;
        yield EventReceived(event);
      }
      if (page.cursor > cursor) cursor = page.cursor;
      // A finished job may still have events to read; it is over once a poll
      // brings nothing new.
      if (finishedStatuses.contains(page.status) && fresh == 0) {
        yield FollowEnded(page.status);
        return;
      }
      await Future<void>.delayed(pollInterval);
    }
  }

  static JobEvent? _eventOf(SseEvent sse) {
    final id = int.tryParse(sse.id ?? '');
    if (id == null) return null;
    final Object? decoded;
    try {
      decoded = jsonDecode(sse.data);
    } on FormatException {
      return null;
    }
    final data = decoded is Map<String, Object?>
        ? decoded
        : <String, Object?>{};
    return JobEvent(id: id, type: sse.event, data: data);
  }

  static String _statusOf(String data) {
    try {
      final decoded = jsonDecode(data);
      if (decoded is Map && decoded['status'] is String) {
        return decoded['status'] as String;
      }
    } on FormatException {
      // fall through
    }
    return 'unknown';
  }
}
