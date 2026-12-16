import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:novelist_app/core/sse/sse_parser.dart';

List<SseEvent> all(String text) => SseParser().add(text).toList();

Future<List<SseEvent>> viaBytes(List<List<int>> chunks) =>
    parseSse(Stream.fromIterable(chunks)).toList();

void main() {
  group('the event-stream format', () {
    test('an event is its fields up to a blank line', () {
      final events = all('id: 7\nevent: scene.committed\ndata: {"a":1}\n\n');
      expect(events, hasLength(1));
      expect(events.single.id, '7');
      expect(events.single.event, 'scene.committed');
      expect(events.single.data, '{"a":1}');
    });

    test('data lines are joined with a newline and one space is dropped', () {
      final events = all('data: one\ndata:  two\ndata:three\n\n');
      expect(events.single.data, 'one\n two\nthree');
    });

    test('the event type is "message" when none was given', () {
      expect(all('data: x\n\n').single.event, 'message');
    });

    test('CRLF, LF and CR all end a line', () {
      for (final eol in ['\r\n', '\n', '\r']) {
        final events = all('id: 1${eol}data: a$eol$eol');
        expect(events, hasLength(1), reason: eol.codeUnits.toString());
        expect(events.single.data, 'a');
      }
    });

    test('comments (the server keep-alive) are not events', () {
      expect(all(': keepalive\n\n'), isEmpty);
      final events = all(': hi\ndata: x\n\n');
      expect(events.single.data, 'x');
    });

    test('an event with no data is not sent, and does not leak its type', () {
      final events = all('event: ping\n\ndata: x\n\n');
      expect(events, hasLength(1));
      expect(events.single.event, 'message');
    });

    test('the id persists until another replaces it', () {
      final parser = SseParser();
      final events = [
        ...parser.add('id: 5\ndata: a\n\n'),
        ...parser.add('data: b\n\n'),
        ...parser.add('id: 6\ndata: c\n\n'),
      ];
      expect(events.map((e) => e.id), ['5', '5', '6']);
    });

    test('an id with a NUL character is ignored', () {
      final events = all('id: 1\nid: 2\u0000\ndata: a\n\n');
      expect(events.single.id, '1');
    });

    test('unknown fields and a leading byte-order mark are ignored', () {
      final events = all('﻿retry: 3000\nfoo: bar\ndata: ok\n\n');
      expect(events.single.data, 'ok');
    });

    test('a line without a colon is a field with an empty value', () {
      final events = all('data\n\n');
      expect(events.single.data, '');
    });
  });

  group('pieces cut anywhere', () {
    test('every possible cut of a stream gives the same events', () {
      const stream =
          'id: 1\r\nevent: a\r\ndata: {"x":"y"}\r\n\r\n'
          ': keepalive\n\n'
          'id: 2\nevent: end\ndata: {"status":"succeeded"}\n\n';
      final expected = all(stream).map((e) => '${e.id}/${e.event}/${e.data}');
      for (var cut = 0; cut <= stream.length; cut++) {
        final parser = SseParser();
        final got = [
          ...parser.add(stream.substring(0, cut)),
          ...parser.add(stream.substring(cut)),
        ].map((e) => '${e.id}/${e.event}/${e.data}');
        expect(got, expected, reason: 'cut at $cut');
      }
    });

    test('a CR at the end of one piece and the LF at the start of the next '
        'are one line ending', () {
      final parser = SseParser();
      final events = [
        ...parser.add('data: a\r'),
        ...parser.add('\n\r'),
        ...parser.add('\n'),
      ];
      expect(events, hasLength(1));
    });

    test('a Bangla character cut between two byte chunks survives', () {
      final bytes = utf8.encode('id: 1\ndata: "শুরু ক্ষ"\n\n');
      for (var cut = 1; cut < bytes.length; cut++) {
        final events = viaBytes([bytes.sublist(0, cut), bytes.sublist(cut)]);
        expect(
          events.then((e) => e.single.data),
          completion('"শুরু ক্ষ"'),
          reason: 'cut at $cut',
        );
      }
    });
  });
}
