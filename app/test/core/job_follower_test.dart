import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:novelist_app/core/sse/job_follower.dart';

final streamUri = Uri.parse('http://server.test/v1/jobs/J/events/stream');

String frame(int id, String type, Map<String, Object?> data) =>
    'id: $id\nevent: $type\ndata: ${jsonEncode(data)}\n\n';

String end(int id, String status) =>
    'id: $id\nevent: end\ndata: {"status":"$status"}\n\n';

http.StreamedResponse streamOf(Iterable<String> chunks, {int status = 200}) {
  return http.StreamedResponse(
    Stream.fromIterable(chunks.map(utf8.encode)),
    status,
    headers: {'content-type': 'text/event-stream'},
  );
}

JobFollower follower(http.Client client, {Poller? poll, int maxFailures = 3}) {
  return JobFollower(
    client: client,
    streamUri: streamUri,
    headers: {'Authorization': 'Bearer nvl_test'},
    poll: poll ?? (after) async => throw StateError('no polling expected'),
    maxStreamFailures: maxFailures,
    pollInterval: Duration.zero,
    backoff: (_) => Duration.zero,
    reconnectDelay: Duration.zero,
  );
}

List<String> describe(List<FollowUpdate> updates) => [
  for (final u in updates)
    switch (u) {
      EventReceived(:final event) => 'event ${event.id} ${event.type}',
      FollowEnded(:final status) => 'end $status',
      FollowReconnecting(:final attempt) => 'reconnect $attempt',
      FollowPolling() => 'polling',
    },
];

void main() {
  test('events arrive in order and the stream ends with the job', () async {
    final client = MockClient.streaming((request, body) async {
      return streamOf([
        frame(1, 'status', {'to': 'running'}),
        ': keepalive\n\n',
        frame(2, 'scene.committed', {'ordinal': 1, 'words': 812}),
        end(2, 'succeeded'),
      ]);
    });
    final updates = await follower(client).follow().toList();
    expect(describe(updates), [
      'event 1 status',
      'event 2 scene.committed',
      'end succeeded',
    ]);
    final committed = (updates[1] as EventReceived).event;
    expect(committed.data['words'], 812);
  });

  test('the request carries the token and asks for an event stream', () async {
    late http.BaseRequest seen;
    final client = MockClient.streaming((request, body) async {
      seen = request;
      return streamOf([end(0, 'succeeded')]);
    });
    await follower(client).follow().toList();
    expect(seen.headers['Authorization'], 'Bearer nvl_test');
    expect(seen.headers['Accept'], 'text/event-stream');
    expect(seen.headers.containsKey('Last-Event-ID'), isFalse);
    expect(seen.url.queryParameters, isEmpty);
  });

  test(
    'a dropped stream resumes after the last event, with no repeats',
    () async {
      final seen = <http.BaseRequest>[];
      final client = MockClient.streaming((request, body) async {
        seen.add(request);
        if (seen.length == 1) {
          // The connection drops after event 2, with no end.
          return streamOf([
            frame(1, 'status', {}),
            frame(2, 'scene.committed', {'ordinal': 1}),
          ]);
        }
        // The server resends event 2 as well as the new ones.
        return streamOf([
          frame(2, 'scene.committed', {'ordinal': 1}),
          frame(3, 'scene.committed', {'ordinal': 2}),
          end(3, 'succeeded'),
        ]);
      });
      final updates = await follower(client).follow().toList();
      expect(describe(updates), [
        'event 1 status',
        'event 2 scene.committed',
        'event 3 scene.committed',
        'end succeeded',
      ]);
      expect(seen, hasLength(2));
      expect(seen[1].headers['Last-Event-ID'], '2');
      expect(seen[1].url.queryParameters['after'], '2');
    },
  );

  test(
    'starting from a known event asks only for what came after it',
    () async {
      late http.BaseRequest seen;
      final client = MockClient.streaming((request, body) async {
        seen = request;
        return streamOf([frame(5, 'status', {}), end(5, 'succeeded')]);
      });
      final updates = await follower(client).follow(after: 4).toList();
      expect(describe(updates), ['event 5 status', 'end succeeded']);
      expect(seen.headers['Last-Event-ID'], '4');
    },
  );

  test('a network error is retried, then the stream carries on', () async {
    var calls = 0;
    final client = MockClient.streaming((request, body) async {
      calls++;
      if (calls == 1) throw const SocketException('connection reset');
      return streamOf([frame(1, 'status', {}), end(1, 'succeeded')]);
    });
    final updates = await follower(client).follow().toList();
    expect(describe(updates), [
      'reconnect 1',
      'event 1 status',
      'end succeeded',
    ]);
  });

  for (final code in [401, 403, 404, 422]) {
    test('a $code is refused at once and not retried', () async {
      var calls = 0;
      final client = MockClient.streaming((request, body) async {
        calls++;
        return streamOf(['{"code":"auth.invalid_token"}'], status: code);
      });
      await expectLater(
        follower(client).follow().toList(),
        throwsA(isA<FollowRefused>().having((e) => e.statusCode, 'code', code)),
      );
      expect(calls, 1);
    });
  }

  test(
    'a server that keeps failing is given up on, and events are polled',
    () async {
      var streams = 0;
      final client = MockClient.streaming((request, body) async {
        streams++;
        return streamOf(['oops'], status: 503);
      });
      final polls = <int>[];
      final pages = [
        JobEventsPage(
          items: [
            const JobEvent(id: 1, type: 'status', data: {}),
            const JobEvent(id: 2, type: 'scene.committed', data: {}),
          ],
          cursor: 2,
          status: 'running',
        ),
        const JobEventsPage(items: [], cursor: 2, status: 'running'),
        JobEventsPage(
          items: [const JobEvent(id: 3, type: 'scene.committed', data: {})],
          cursor: 3,
          status: 'succeeded',
        ),
        const JobEventsPage(items: [], cursor: 3, status: 'succeeded'),
      ];
      final updates = await follower(
        client,
        poll: (after) async {
          polls.add(after);
          return pages[polls.length - 1];
        },
      ).follow().toList();
      expect(streams, 3);
      expect(describe(updates), [
        'reconnect 1',
        'reconnect 2',
        'reconnect 3',
        'polling',
        'event 1 status',
        'event 2 scene.committed',
        'event 3 scene.committed',
        'end succeeded',
      ]);
      expect(polls, [0, 2, 2, 3]);
    },
  );

  test('polling never repeats an event the page repeats', () async {
    final client = MockClient.streaming(
      (request, body) async => streamOf([], status: 502),
    );
    var round = 0;
    final updates = await follower(
      client,
      maxFailures: 1,
      poll: (after) async {
        round++;
        const e1 = JobEvent(id: 1, type: 'status', data: {});
        if (round == 1) {
          return const JobEventsPage(items: [e1], cursor: 1, status: 'running');
        }
        return const JobEventsPage(items: [e1], cursor: 1, status: 'failed');
      },
    ).follow().toList();
    expect(describe(updates), [
      'reconnect 1',
      'polling',
      'event 1 status',
      'end failed',
    ]);
  });

  test('stopping to listen stops the work', () async {
    final controller = StreamController<List<int>>();
    var closed = false;
    controller.onCancel = () => closed = true;
    final client = MockClient.streaming((request, body) async {
      return http.StreamedResponse(controller.stream, 200);
    });
    final received = <FollowUpdate>[];
    final done = Completer<void>();
    late StreamSubscription<FollowUpdate> subscription;
    subscription = follower(client).follow().listen((update) {
      received.add(update);
      unawaited(subscription.cancel().then((_) => done.complete()));
    });
    controller.add(utf8.encode(frame(1, 'status', {})));
    await done.future;
    expect(describe(received), ['event 1 status']);
    expect(closed, isTrue);
  });

  group('against a real HTTP server that sends events as they happen', () {
    late HttpServer server;
    late int connections;
    final seenHeaders = <String?>[];

    setUp(() async {
      connections = 0;
      seenHeaders.clear();
      server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      unawaited(() async {
        await for (final request in server) {
          connections++;
          seenHeaders.add(request.headers.value('last-event-id'));
          final response = request.response
            ..headers.contentType = ContentType('text', 'event-stream');
          response.bufferOutput = false;
          if (connections == 1) {
            // Two events, a long pause and then a cut mid-event.
            response.write(frame(1, 'status', {'to': 'running'}));
            await response.flush();
            await Future<void>.delayed(const Duration(milliseconds: 150));
            response.write(frame(2, 'scene.committed', {'ordinal': 1}));
            await response.flush();
            await Future<void>.delayed(const Duration(milliseconds: 100));
            response.write('id: 3\nevent: scene.com'); // never finished
            await response.flush();
            await response.close();
          } else {
            response.write(frame(3, 'scene.committed', {'ordinal': 2}));
            response.write(end(3, 'succeeded'));
            await response.close();
          }
        }
      }());
    });

    tearDown(() => server.close(force: true));

    test('events are delivered while the server is still sending', () async {
      final client = http.Client();
      addTearDown(client.close);
      final uri = Uri.parse(
        'http://127.0.0.1:${server.port}/v1/jobs/J/events/stream',
      );
      final arrival = <String, int>{};
      final watch = Stopwatch()..start();
      final updates = <FollowUpdate>[];
      await JobFollower(
        client: client,
        streamUri: uri,
        headers: const {'Authorization': 'Bearer nvl_test'},
        poll: (after) async => throw StateError('no polling expected'),
        reconnectDelay: Duration.zero,
        backoff: (_) => Duration.zero,
      ).follow().forEach((update) {
        updates.add(update);
        if (update is EventReceived) {
          arrival['${update.event.id}'] = watch.elapsedMilliseconds;
        }
      });
      expect(describe(updates), [
        'event 1 status',
        'event 2 scene.committed',
        'event 3 scene.committed',
        'end succeeded',
      ]);
      // Event 1 was handed over long before the server's pause was over, so the
      // body is read as it arrives and not at the end.
      expect(arrival['1']!, lessThan(120));
      expect(arrival['2']!, greaterThan(120));
      expect(connections, 2);
      expect(seenHeaders, [null, '2']);
    });
  });
}
