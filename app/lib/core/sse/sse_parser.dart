import 'dart:convert';

/// One server-sent event, as the stream defines it.
class SseEvent {
  const SseEvent({required this.event, required this.data, this.id});

  /// The `event:` field, or `message` when there was none.
  final String event;

  /// The `data:` lines joined by a newline.
  final String data;

  /// The `id:` in force when the event was sent (it persists from event to
  /// event until another `id:` replaces it).
  final String? id;

  @override
  String toString() => 'SseEvent($event, id: $id, ${data.length} chars)';
}

/// A parser for the `text/event-stream` format that accepts text in pieces cut
/// anywhere, including between a carriage return and its line feed.
///
/// Rules (from the HTML living standard): lines end with CRLF, LF or CR; a
/// blank line sends the event; `:` starts a comment; `field: value` drops one
/// space after the colon; unknown fields are ignored; an event without data is
/// not sent.
class SseParser {
  final StringBuffer _line = StringBuffer();
  bool _afterCarriageReturn = false;
  bool _atStart = true;

  final StringBuffer _data = StringBuffer();
  bool _hasData = false;
  String _event = '';
  String? _lastId;

  /// Feeds a piece of the stream and returns the events it completed.
  Iterable<SseEvent> add(String chunk) sync* {
    var text = chunk;
    if (_atStart && text.isNotEmpty) {
      _atStart = false;
      if (text.codeUnitAt(0) == 0xFEFF) text = text.substring(1);
    }
    for (var i = 0; i < text.length; i++) {
      final unit = text[i];
      if (_afterCarriageReturn) {
        _afterCarriageReturn = false;
        if (unit == '\n') continue; // the second half of CRLF
      }
      if (unit == '\r' || unit == '\n') {
        _afterCarriageReturn = unit == '\r';
        final event = _endOfLine(_line.toString());
        _line.clear();
        if (event != null) yield event;
      } else {
        _line.write(unit);
      }
    }
  }

  SseEvent? _endOfLine(String line) {
    if (line.isEmpty) return _dispatch();
    if (line.startsWith(':')) return null;
    final colon = line.indexOf(':');
    final field = colon < 0 ? line : line.substring(0, colon);
    var value = colon < 0 ? '' : line.substring(colon + 1);
    if (value.startsWith(' ')) value = value.substring(1);
    switch (field) {
      case 'event':
        _event = value;
      case 'data':
        if (_hasData) _data.write('\n');
        _data.write(value);
        _hasData = true;
      case 'id':
        if (!value.contains('\u0000')) _lastId = value;
    }
    return null;
  }

  SseEvent? _dispatch() {
    final event = _event;
    final hasData = _hasData;
    final data = _data.toString();
    _event = '';
    _data.clear();
    _hasData = false;
    if (!hasData) return null;
    return SseEvent(
      event: event.isEmpty ? 'message' : event,
      data: data,
      id: _lastId,
    );
  }
}

/// The events in a stream of bytes. A multi-byte character cut between two
/// chunks is put back together before it is read.
Stream<SseEvent> parseSse(Stream<List<int>> bytes) async* {
  final parser = SseParser();
  await for (final text in bytes.cast<List<int>>().transform(utf8.decoder)) {
    for (final event in parser.add(text)) {
      yield event;
    }
  }
}
