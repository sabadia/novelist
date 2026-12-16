// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'evidence_view.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$EvidenceView extends EvidenceView {
  @override
  final int end;
  @override
  final String revisionId;
  @override
  final int start;

  factory _$EvidenceView([void Function(EvidenceViewBuilder)? updates]) =>
      (EvidenceViewBuilder()..update(updates))._build();

  _$EvidenceView._(
      {required this.end, required this.revisionId, required this.start})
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
        revisionId == other.revisionId &&
        start == other.start;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, end.hashCode);
    _$hash = $jc(_$hash, revisionId.hashCode);
    _$hash = $jc(_$hash, start.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'EvidenceView')
          ..add('end', end)
          ..add('revisionId', revisionId)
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

  String? _revisionId;
  String? get revisionId => _$this._revisionId;
  set revisionId(String? revisionId) => _$this._revisionId = revisionId;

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
      _revisionId = $v.revisionId;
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
          revisionId: BuiltValueNullFieldError.checkNotNull(
              revisionId, r'EvidenceView', 'revisionId'),
          start: BuiltValueNullFieldError.checkNotNull(
              start, r'EvidenceView', 'start'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
