// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pairing_created.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$PairingCreated extends PairingCreated {
  @override
  final String code;
  @override
  final DateTime expiresAt;
  @override
  final String name;
  @override
  final NovelistDomainAuthRole role;

  factory _$PairingCreated([void Function(PairingCreatedBuilder)? updates]) =>
      (PairingCreatedBuilder()..update(updates))._build();

  _$PairingCreated._(
      {required this.code,
      required this.expiresAt,
      required this.name,
      required this.role})
      : super._();
  @override
  PairingCreated rebuild(void Function(PairingCreatedBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  PairingCreatedBuilder toBuilder() => PairingCreatedBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is PairingCreated &&
        code == other.code &&
        expiresAt == other.expiresAt &&
        name == other.name &&
        role == other.role;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, code.hashCode);
    _$hash = $jc(_$hash, expiresAt.hashCode);
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jc(_$hash, role.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'PairingCreated')
          ..add('code', code)
          ..add('expiresAt', expiresAt)
          ..add('name', name)
          ..add('role', role))
        .toString();
  }
}

class PairingCreatedBuilder
    implements Builder<PairingCreated, PairingCreatedBuilder> {
  _$PairingCreated? _$v;

  String? _code;
  String? get code => _$this._code;
  set code(String? code) => _$this._code = code;

  DateTime? _expiresAt;
  DateTime? get expiresAt => _$this._expiresAt;
  set expiresAt(DateTime? expiresAt) => _$this._expiresAt = expiresAt;

  String? _name;
  String? get name => _$this._name;
  set name(String? name) => _$this._name = name;

  NovelistDomainAuthRole? _role;
  NovelistDomainAuthRole? get role => _$this._role;
  set role(NovelistDomainAuthRole? role) => _$this._role = role;

  PairingCreatedBuilder() {
    PairingCreated._defaults(this);
  }

  PairingCreatedBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _code = $v.code;
      _expiresAt = $v.expiresAt;
      _name = $v.name;
      _role = $v.role;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(PairingCreated other) {
    _$v = other as _$PairingCreated;
  }

  @override
  void update(void Function(PairingCreatedBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  PairingCreated build() => _build();

  _$PairingCreated _build() {
    final _$result = _$v ??
        _$PairingCreated._(
          code: BuiltValueNullFieldError.checkNotNull(
              code, r'PairingCreated', 'code'),
          expiresAt: BuiltValueNullFieldError.checkNotNull(
              expiresAt, r'PairingCreated', 'expiresAt'),
          name: BuiltValueNullFieldError.checkNotNull(
              name, r'PairingCreated', 'name'),
          role: BuiltValueNullFieldError.checkNotNull(
              role, r'PairingCreated', 'role'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
