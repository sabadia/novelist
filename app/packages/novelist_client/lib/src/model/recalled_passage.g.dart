// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'recalled_passage.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$RecalledPassage extends RecalledPassage {
  @override
  final BuiltList<String> channels;
  @override
  final int end;
  @override
  final int ordinal;
  @override
  final String revisionId;
  @override
  final String sceneId;
  @override
  final num score;
  @override
  final int start;
  @override
  final String text;

  factory _$RecalledPassage([void Function(RecalledPassageBuilder)? updates]) =>
      (RecalledPassageBuilder()..update(updates))._build();

  _$RecalledPassage._(
      {required this.channels,
      required this.end,
      required this.ordinal,
      required this.revisionId,
      required this.sceneId,
      required this.score,
      required this.start,
      required this.text})
      : super._();
  @override
  RecalledPassage rebuild(void Function(RecalledPassageBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  RecalledPassageBuilder toBuilder() => RecalledPassageBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is RecalledPassage &&
        channels == other.channels &&
        end == other.end &&
        ordinal == other.ordinal &&
        revisionId == other.revisionId &&
        sceneId == other.sceneId &&
        score == other.score &&
        start == other.start &&
        text == other.text;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, channels.hashCode);
    _$hash = $jc(_$hash, end.hashCode);
    _$hash = $jc(_$hash, ordinal.hashCode);
    _$hash = $jc(_$hash, revisionId.hashCode);
    _$hash = $jc(_$hash, sceneId.hashCode);
    _$hash = $jc(_$hash, score.hashCode);
    _$hash = $jc(_$hash, start.hashCode);
    _$hash = $jc(_$hash, text.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'RecalledPassage')
          ..add('channels', channels)
          ..add('end', end)
          ..add('ordinal', ordinal)
          ..add('revisionId', revisionId)
          ..add('sceneId', sceneId)
          ..add('score', score)
          ..add('start', start)
          ..add('text', text))
        .toString();
  }
}

class RecalledPassageBuilder
    implements Builder<RecalledPassage, RecalledPassageBuilder> {
  _$RecalledPassage? _$v;

  ListBuilder<String>? _channels;
  ListBuilder<String> get channels =>
      _$this._channels ??= ListBuilder<String>();
  set channels(ListBuilder<String>? channels) => _$this._channels = channels;

  int? _end;
  int? get end => _$this._end;
  set end(int? end) => _$this._end = end;

  int? _ordinal;
  int? get ordinal => _$this._ordinal;
  set ordinal(int? ordinal) => _$this._ordinal = ordinal;

  String? _revisionId;
  String? get revisionId => _$this._revisionId;
  set revisionId(String? revisionId) => _$this._revisionId = revisionId;

  String? _sceneId;
  String? get sceneId => _$this._sceneId;
  set sceneId(String? sceneId) => _$this._sceneId = sceneId;

  num? _score;
  num? get score => _$this._score;
  set score(num? score) => _$this._score = score;

  int? _start;
  int? get start => _$this._start;
  set start(int? start) => _$this._start = start;

  String? _text;
  String? get text => _$this._text;
  set text(String? text) => _$this._text = text;

  RecalledPassageBuilder() {
    RecalledPassage._defaults(this);
  }

  RecalledPassageBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _channels = $v.channels.toBuilder();
      _end = $v.end;
      _ordinal = $v.ordinal;
      _revisionId = $v.revisionId;
      _sceneId = $v.sceneId;
      _score = $v.score;
      _start = $v.start;
      _text = $v.text;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(RecalledPassage other) {
    _$v = other as _$RecalledPassage;
  }

  @override
  void update(void Function(RecalledPassageBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  RecalledPassage build() => _build();

  _$RecalledPassage _build() {
    _$RecalledPassage _$result;
    try {
      _$result = _$v ??
          _$RecalledPassage._(
            channels: channels.build(),
            end: BuiltValueNullFieldError.checkNotNull(
                end, r'RecalledPassage', 'end'),
            ordinal: BuiltValueNullFieldError.checkNotNull(
                ordinal, r'RecalledPassage', 'ordinal'),
            revisionId: BuiltValueNullFieldError.checkNotNull(
                revisionId, r'RecalledPassage', 'revisionId'),
            sceneId: BuiltValueNullFieldError.checkNotNull(
                sceneId, r'RecalledPassage', 'sceneId'),
            score: BuiltValueNullFieldError.checkNotNull(
                score, r'RecalledPassage', 'score'),
            start: BuiltValueNullFieldError.checkNotNull(
                start, r'RecalledPassage', 'start'),
            text: BuiltValueNullFieldError.checkNotNull(
                text, r'RecalledPassage', 'text'),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'channels';
        channels.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'RecalledPassage', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
