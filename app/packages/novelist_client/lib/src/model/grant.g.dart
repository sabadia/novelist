// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'grant.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$Grant extends Grant {
  @override
  final String novelId;
  @override
  final NovelistDomainAuthRole role;

  factory _$Grant([void Function(GrantBuilder)? updates]) =>
      (GrantBuilder()..update(updates))._build();

  _$Grant._({required this.novelId, required this.role}) : super._();
  @override
  Grant rebuild(void Function(GrantBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  GrantBuilder toBuilder() => GrantBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is Grant && novelId == other.novelId && role == other.role;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, novelId.hashCode);
    _$hash = $jc(_$hash, role.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'Grant')
          ..add('novelId', novelId)
          ..add('role', role))
        .toString();
  }
}

class GrantBuilder implements Builder<Grant, GrantBuilder> {
  _$Grant? _$v;

  String? _novelId;
  String? get novelId => _$this._novelId;
  set novelId(String? novelId) => _$this._novelId = novelId;

  NovelistDomainAuthRole? _role;
  NovelistDomainAuthRole? get role => _$this._role;
  set role(NovelistDomainAuthRole? role) => _$this._role = role;

  GrantBuilder() {
    Grant._defaults(this);
  }

  GrantBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _novelId = $v.novelId;
      _role = $v.role;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(Grant other) {
    _$v = other as _$Grant;
  }

  @override
  void update(void Function(GrantBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  Grant build() => _build();

  _$Grant _build() {
    final _$result = _$v ??
        _$Grant._(
          novelId: BuiltValueNullFieldError.checkNotNull(
              novelId, r'Grant', 'novelId'),
          role: BuiltValueNullFieldError.checkNotNull(role, r'Grant', 'role'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
