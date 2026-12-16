// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'reason_view.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ReasonView extends ReasonView {
  @override
  final String entityId;
  @override
  final String? entityName;
  @override
  final ReasonKind kind;
  @override
  final String? predicate;

  factory _$ReasonView([void Function(ReasonViewBuilder)? updates]) =>
      (ReasonViewBuilder()..update(updates))._build();

  _$ReasonView._(
      {required this.entityId,
      this.entityName,
      required this.kind,
      this.predicate})
      : super._();
  @override
  ReasonView rebuild(void Function(ReasonViewBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ReasonViewBuilder toBuilder() => ReasonViewBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ReasonView &&
        entityId == other.entityId &&
        entityName == other.entityName &&
        kind == other.kind &&
        predicate == other.predicate;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, entityId.hashCode);
    _$hash = $jc(_$hash, entityName.hashCode);
    _$hash = $jc(_$hash, kind.hashCode);
    _$hash = $jc(_$hash, predicate.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ReasonView')
          ..add('entityId', entityId)
          ..add('entityName', entityName)
          ..add('kind', kind)
          ..add('predicate', predicate))
        .toString();
  }
}

class ReasonViewBuilder implements Builder<ReasonView, ReasonViewBuilder> {
  _$ReasonView? _$v;

  String? _entityId;
  String? get entityId => _$this._entityId;
  set entityId(String? entityId) => _$this._entityId = entityId;

  String? _entityName;
  String? get entityName => _$this._entityName;
  set entityName(String? entityName) => _$this._entityName = entityName;

  ReasonKind? _kind;
  ReasonKind? get kind => _$this._kind;
  set kind(ReasonKind? kind) => _$this._kind = kind;

  String? _predicate;
  String? get predicate => _$this._predicate;
  set predicate(String? predicate) => _$this._predicate = predicate;

  ReasonViewBuilder() {
    ReasonView._defaults(this);
  }

  ReasonViewBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _entityId = $v.entityId;
      _entityName = $v.entityName;
      _kind = $v.kind;
      _predicate = $v.predicate;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ReasonView other) {
    _$v = other as _$ReasonView;
  }

  @override
  void update(void Function(ReasonViewBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ReasonView build() => _build();

  _$ReasonView _build() {
    final _$result = _$v ??
        _$ReasonView._(
          entityId: BuiltValueNullFieldError.checkNotNull(
              entityId, r'ReasonView', 'entityId'),
          entityName: entityName,
          kind: BuiltValueNullFieldError.checkNotNull(
              kind, r'ReasonView', 'kind'),
          predicate: predicate,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
