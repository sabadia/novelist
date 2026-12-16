// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cause_view.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$CauseView extends CauseView {
  @override
  final int? ordinal;
  @override
  final String revisionId;
  @override
  final String sceneId;

  factory _$CauseView([void Function(CauseViewBuilder)? updates]) =>
      (CauseViewBuilder()..update(updates))._build();

  _$CauseView._({this.ordinal, required this.revisionId, required this.sceneId})
      : super._();
  @override
  CauseView rebuild(void Function(CauseViewBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  CauseViewBuilder toBuilder() => CauseViewBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is CauseView &&
        ordinal == other.ordinal &&
        revisionId == other.revisionId &&
        sceneId == other.sceneId;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, ordinal.hashCode);
    _$hash = $jc(_$hash, revisionId.hashCode);
    _$hash = $jc(_$hash, sceneId.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'CauseView')
          ..add('ordinal', ordinal)
          ..add('revisionId', revisionId)
          ..add('sceneId', sceneId))
        .toString();
  }
}

class CauseViewBuilder implements Builder<CauseView, CauseViewBuilder> {
  _$CauseView? _$v;

  int? _ordinal;
  int? get ordinal => _$this._ordinal;
  set ordinal(int? ordinal) => _$this._ordinal = ordinal;

  String? _revisionId;
  String? get revisionId => _$this._revisionId;
  set revisionId(String? revisionId) => _$this._revisionId = revisionId;

  String? _sceneId;
  String? get sceneId => _$this._sceneId;
  set sceneId(String? sceneId) => _$this._sceneId = sceneId;

  CauseViewBuilder() {
    CauseView._defaults(this);
  }

  CauseViewBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _ordinal = $v.ordinal;
      _revisionId = $v.revisionId;
      _sceneId = $v.sceneId;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(CauseView other) {
    _$v = other as _$CauseView;
  }

  @override
  void update(void Function(CauseViewBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  CauseView build() => _build();

  _$CauseView _build() {
    final _$result = _$v ??
        _$CauseView._(
          ordinal: ordinal,
          revisionId: BuiltValueNullFieldError.checkNotNull(
              revisionId, r'CauseView', 'revisionId'),
          sceneId: BuiltValueNullFieldError.checkNotNull(
              sceneId, r'CauseView', 'sceneId'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
