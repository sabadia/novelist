// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'token_create.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$TokenCreate extends TokenCreate {
  @override
  final bool? adultContent;
  @override
  final bool? agent;
  @override
  final int? expiresInDays;
  @override
  final BuiltList<Grant>? grants;
  @override
  final String name;
  @override
  final NovelistDomainAuthRole role;

  factory _$TokenCreate([void Function(TokenCreateBuilder)? updates]) =>
      (TokenCreateBuilder()..update(updates))._build();

  _$TokenCreate._(
      {this.adultContent,
      this.agent,
      this.expiresInDays,
      this.grants,
      required this.name,
      required this.role})
      : super._();
  @override
  TokenCreate rebuild(void Function(TokenCreateBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  TokenCreateBuilder toBuilder() => TokenCreateBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is TokenCreate &&
        adultContent == other.adultContent &&
        agent == other.agent &&
        expiresInDays == other.expiresInDays &&
        grants == other.grants &&
        name == other.name &&
        role == other.role;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, adultContent.hashCode);
    _$hash = $jc(_$hash, agent.hashCode);
    _$hash = $jc(_$hash, expiresInDays.hashCode);
    _$hash = $jc(_$hash, grants.hashCode);
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jc(_$hash, role.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'TokenCreate')
          ..add('adultContent', adultContent)
          ..add('agent', agent)
          ..add('expiresInDays', expiresInDays)
          ..add('grants', grants)
          ..add('name', name)
          ..add('role', role))
        .toString();
  }
}

class TokenCreateBuilder implements Builder<TokenCreate, TokenCreateBuilder> {
  _$TokenCreate? _$v;

  bool? _adultContent;
  bool? get adultContent => _$this._adultContent;
  set adultContent(bool? adultContent) => _$this._adultContent = adultContent;

  bool? _agent;
  bool? get agent => _$this._agent;
  set agent(bool? agent) => _$this._agent = agent;

  int? _expiresInDays;
  int? get expiresInDays => _$this._expiresInDays;
  set expiresInDays(int? expiresInDays) =>
      _$this._expiresInDays = expiresInDays;

  ListBuilder<Grant>? _grants;
  ListBuilder<Grant> get grants => _$this._grants ??= ListBuilder<Grant>();
  set grants(ListBuilder<Grant>? grants) => _$this._grants = grants;

  String? _name;
  String? get name => _$this._name;
  set name(String? name) => _$this._name = name;

  NovelistDomainAuthRole? _role;
  NovelistDomainAuthRole? get role => _$this._role;
  set role(NovelistDomainAuthRole? role) => _$this._role = role;

  TokenCreateBuilder() {
    TokenCreate._defaults(this);
  }

  TokenCreateBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _adultContent = $v.adultContent;
      _agent = $v.agent;
      _expiresInDays = $v.expiresInDays;
      _grants = $v.grants?.toBuilder();
      _name = $v.name;
      _role = $v.role;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(TokenCreate other) {
    _$v = other as _$TokenCreate;
  }

  @override
  void update(void Function(TokenCreateBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  TokenCreate build() => _build();

  _$TokenCreate _build() {
    _$TokenCreate _$result;
    try {
      _$result = _$v ??
          _$TokenCreate._(
            adultContent: adultContent,
            agent: agent,
            expiresInDays: expiresInDays,
            grants: _grants?.build(),
            name: BuiltValueNullFieldError.checkNotNull(
                name, r'TokenCreate', 'name'),
            role: BuiltValueNullFieldError.checkNotNull(
                role, r'TokenCreate', 'role'),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'grants';
        _grants?.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'TokenCreate', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
