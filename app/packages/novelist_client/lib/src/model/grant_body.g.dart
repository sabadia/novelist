// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'grant_body.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$GrantBody extends GrantBody {
  @override
  final NovelistDomainAuthRole role;

  factory _$GrantBody([void Function(GrantBodyBuilder)? updates]) =>
      (GrantBodyBuilder()..update(updates))._build();

  _$GrantBody._({required this.role}) : super._();
  @override
  GrantBody rebuild(void Function(GrantBodyBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  GrantBodyBuilder toBuilder() => GrantBodyBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is GrantBody && role == other.role;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, role.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'GrantBody')..add('role', role))
        .toString();
  }
}

class GrantBodyBuilder implements Builder<GrantBody, GrantBodyBuilder> {
  _$GrantBody? _$v;

  NovelistDomainAuthRole? _role;
  NovelistDomainAuthRole? get role => _$this._role;
  set role(NovelistDomainAuthRole? role) => _$this._role = role;

  GrantBodyBuilder() {
    GrantBody._defaults(this);
  }

  GrantBodyBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _role = $v.role;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(GrantBody other) {
    _$v = other as _$GrantBody;
  }

  @override
  void update(void Function(GrantBodyBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  GrantBody build() => _build();

  _$GrantBody _build() {
    final _$result = _$v ??
        _$GrantBody._(
          role:
              BuiltValueNullFieldError.checkNotNull(role, r'GrantBody', 'role'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
