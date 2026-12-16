// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'evidence_view.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$EvidenceView extends EvidenceView {
  @override
  final int end;
  @override
  final String? quote;
  @override
  final String revisionId;
  @override
  final String? sceneId;
  @override
  final int? sceneOrdinal;
  @override
  final int start;

  factory _$EvidenceView([void Function(EvidenceViewBuilder)? updates]) =>
      (EvidenceViewBuilder()..update(updates))._build();

  _$EvidenceView._(
      {required this.end,
      this.quote,
      required this.revisionId,
      this.sceneId,
      this.sceneOrdinal,
      required this.start})
      : super._();
  @override
  EvidenceView rebuild(void Function(EvidenceViewBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  EvidenceViewBuilder toBuilder() => EvidenceViewBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is EvidenceView &&
        end == other.end &&
        quote == other.quote &&
        revisionId == other.revisionId &&
        sceneId == other.sceneId &&
        sceneOrdinal == other.sceneOrdinal &&
        start == other.start;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, end.hashCode);
    _$hash = $jc(_$hash, quote.hashCode);
    _$hash = $jc(_$hash, revisionId.hashCode);
    _$hash = $jc(_$hash, sceneId.hashCode);
    _$hash = $jc(_$hash, sceneOrdinal.hashCode);
    _$hash = $jc(_$hash, start.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'EvidenceView')
          ..add('end', end)
          ..add('quote', quote)
          ..add('revisionId', revisionId)
          ..add('sceneId', sceneId)
          ..add('sceneOrdinal', sceneOrdinal)
          ..add('start', start))
        .toString();
  }
}

class EvidenceViewBuilder
    implements Builder<EvidenceView, EvidenceViewBuilder> {
  _$EvidenceView? _$v;

  int? _end;
  int? get end => _$this._end;
  set end(int? end) => _$this._end = end;

  String? _quote;
  String? get quote => _$this._quote;
  set quote(String? quote) => _$this._quote = quote;

  String? _revisionId;
  String? get revisionId => _$this._revisionId;
  set revisionId(String? revisionId) => _$this._revisionId = revisionId;

  String? _sceneId;
  String? get sceneId => _$this._sceneId;
  set sceneId(String? sceneId) => _$this._sceneId = sceneId;

  int? _sceneOrdinal;
  int? get sceneOrdinal => _$this._sceneOrdinal;
  set sceneOrdinal(int? sceneOrdinal) => _$this._sceneOrdinal = sceneOrdinal;

  int? _start;
  int? get start => _$this._start;
  set start(int? start) => _$this._start = start;

  EvidenceViewBuilder() {
    EvidenceView._defaults(this);
  }

  EvidenceViewBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _end = $v.end;
      _quote = $v.quote;
      _revisionId = $v.revisionId;
      _sceneId = $v.sceneId;
      _sceneOrdinal = $v.sceneOrdinal;
      _start = $v.start;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(EvidenceView other) {
    _$v = other as _$EvidenceView;
  }

  @override
  void update(void Function(EvidenceViewBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  EvidenceView build() => _build();

  _$EvidenceView _build() {
    final _$result = _$v ??
        _$EvidenceView._(
          end: BuiltValueNullFieldError.checkNotNull(
              end, r'EvidenceView', 'end'),
          quote: quote,
          revisionId: BuiltValueNullFieldError.checkNotNull(
              revisionId, r'EvidenceView', 'revisionId'),
          sceneId: sceneId,
          sceneOrdinal: sceneOrdinal,
          start: BuiltValueNullFieldError.checkNotNull(
              start, r'EvidenceView', 'start'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
