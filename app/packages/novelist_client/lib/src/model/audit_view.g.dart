// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'audit_view.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$AuditView extends AuditView {
  @override
  final String action;
  @override
  final DateTime? at;
  @override
  final BuiltList<String> fields;
  @override
  final String id;
  @override
  final String? targetId;
  @override
  final String targetKind;
  @override
  final String? tokenId;
  @override
  final String tokenName;

  factory _$AuditView([void Function(AuditViewBuilder)? updates]) =>
      (AuditViewBuilder()..update(updates))._build();

  _$AuditView._(
      {required this.action,
      this.at,
      required this.fields,
      required this.id,
      this.targetId,
      required this.targetKind,
      this.tokenId,
      required this.tokenName})
      : super._();
  @override
  AuditView rebuild(void Function(AuditViewBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AuditViewBuilder toBuilder() => AuditViewBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AuditView &&
        action == other.action &&
        at == other.at &&
        fields == other.fields &&
        id == other.id &&
        targetId == other.targetId &&
        targetKind == other.targetKind &&
        tokenId == other.tokenId &&
        tokenName == other.tokenName;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, action.hashCode);
    _$hash = $jc(_$hash, at.hashCode);
    _$hash = $jc(_$hash, fields.hashCode);
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, targetId.hashCode);
    _$hash = $jc(_$hash, targetKind.hashCode);
    _$hash = $jc(_$hash, tokenId.hashCode);
    _$hash = $jc(_$hash, tokenName.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'AuditView')
          ..add('action', action)
          ..add('at', at)
          ..add('fields', fields)
          ..add('id', id)
          ..add('targetId', targetId)
          ..add('targetKind', targetKind)
          ..add('tokenId', tokenId)
          ..add('tokenName', tokenName))
        .toString();
  }
}

class AuditViewBuilder implements Builder<AuditView, AuditViewBuilder> {
  _$AuditView? _$v;

  String? _action;
  String? get action => _$this._action;
  set action(String? action) => _$this._action = action;

  DateTime? _at;
  DateTime? get at => _$this._at;
  set at(DateTime? at) => _$this._at = at;

  ListBuilder<String>? _fields;
  ListBuilder<String> get fields => _$this._fields ??= ListBuilder<String>();
  set fields(ListBuilder<String>? fields) => _$this._fields = fields;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  String? _targetId;
  String? get targetId => _$this._targetId;
  set targetId(String? targetId) => _$this._targetId = targetId;

  String? _targetKind;
  String? get targetKind => _$this._targetKind;
  set targetKind(String? targetKind) => _$this._targetKind = targetKind;

  String? _tokenId;
  String? get tokenId => _$this._tokenId;
  set tokenId(String? tokenId) => _$this._tokenId = tokenId;

  String? _tokenName;
  String? get tokenName => _$this._tokenName;
  set tokenName(String? tokenName) => _$this._tokenName = tokenName;

  AuditViewBuilder() {
    AuditView._defaults(this);
  }

  AuditViewBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _action = $v.action;
      _at = $v.at;
      _fields = $v.fields.toBuilder();
      _id = $v.id;
      _targetId = $v.targetId;
      _targetKind = $v.targetKind;
      _tokenId = $v.tokenId;
      _tokenName = $v.tokenName;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AuditView other) {
    _$v = other as _$AuditView;
  }

  @override
  void update(void Function(AuditViewBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AuditView build() => _build();

  _$AuditView _build() {
    _$AuditView _$result;
    try {
      _$result = _$v ??
          _$AuditView._(
            action: BuiltValueNullFieldError.checkNotNull(
                action, r'AuditView', 'action'),
            at: at,
            fields: fields.build(),
            id: BuiltValueNullFieldError.checkNotNull(id, r'AuditView', 'id'),
            targetId: targetId,
            targetKind: BuiltValueNullFieldError.checkNotNull(
                targetKind, r'AuditView', 'targetKind'),
            tokenId: tokenId,
            tokenName: BuiltValueNullFieldError.checkNotNull(
                tokenName, r'AuditView', 'tokenName'),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'fields';
        fields.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'AuditView', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
