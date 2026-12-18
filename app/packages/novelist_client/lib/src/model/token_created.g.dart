// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'token_created.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$TokenCreated extends TokenCreated {
  @override
  final bool adultContent;
  @override
  final DateTime? adultContentAt;
  @override
  final bool agent;
  @override
  final DateTime? createdAt;
  @override
  final DateTime? expiresAt;
  @override
  final BuiltMap<String, NovelistDomainAuthRole> grants;
  @override
  final String id;
  @override
  final String name;
  @override
  final bool revoked;
  @override
  final NovelistDomainAuthRole role;
  @override
  final String token;

  factory _$TokenCreated([void Function(TokenCreatedBuilder)? updates]) =>
      (TokenCreatedBuilder()..update(updates))._build();

  _$TokenCreated._(
      {required this.adultContent,
      this.adultContentAt,
      required this.agent,
      this.createdAt,
      this.expiresAt,
      required this.grants,
      required this.id,
      required this.name,
      required this.revoked,
      required this.role,
      required this.token})
      : super._();
  @override
  TokenCreated rebuild(void Function(TokenCreatedBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  TokenCreatedBuilder toBuilder() => TokenCreatedBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is TokenCreated &&
        adultContent == other.adultContent &&
        adultContentAt == other.adultContentAt &&
        agent == other.agent &&
        createdAt == other.createdAt &&
        expiresAt == other.expiresAt &&
        grants == other.grants &&
        id == other.id &&
        name == other.name &&
        revoked == other.revoked &&
        role == other.role &&
        token == other.token;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, adultContent.hashCode);
    _$hash = $jc(_$hash, adultContentAt.hashCode);
    _$hash = $jc(_$hash, agent.hashCode);
    _$hash = $jc(_$hash, createdAt.hashCode);
    _$hash = $jc(_$hash, expiresAt.hashCode);
    _$hash = $jc(_$hash, grants.hashCode);
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jc(_$hash, revoked.hashCode);
    _$hash = $jc(_$hash, role.hashCode);
    _$hash = $jc(_$hash, token.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'TokenCreated')
          ..add('adultContent', adultContent)
          ..add('adultContentAt', adultContentAt)
          ..add('agent', agent)
          ..add('createdAt', createdAt)
          ..add('expiresAt', expiresAt)
          ..add('grants', grants)
          ..add('id', id)
          ..add('name', name)
          ..add('revoked', revoked)
          ..add('role', role)
          ..add('token', token))
        .toString();
  }
}

class TokenCreatedBuilder
    implements Builder<TokenCreated, TokenCreatedBuilder> {
  _$TokenCreated? _$v;

  bool? _adultContent;
  bool? get adultContent => _$this._adultContent;
  set adultContent(bool? adultContent) => _$this._adultContent = adultContent;

  DateTime? _adultContentAt;
  DateTime? get adultContentAt => _$this._adultContentAt;
  set adultContentAt(DateTime? adultContentAt) =>
      _$this._adultContentAt = adultContentAt;

  bool? _agent;
  bool? get agent => _$this._agent;
  set agent(bool? agent) => _$this._agent = agent;

  DateTime? _createdAt;
  DateTime? get createdAt => _$this._createdAt;
  set createdAt(DateTime? createdAt) => _$this._createdAt = createdAt;

  DateTime? _expiresAt;
  DateTime? get expiresAt => _$this._expiresAt;
  set expiresAt(DateTime? expiresAt) => _$this._expiresAt = expiresAt;

  MapBuilder<String, NovelistDomainAuthRole>? _grants;
  MapBuilder<String, NovelistDomainAuthRole> get grants =>
      _$this._grants ??= MapBuilder<String, NovelistDomainAuthRole>();
  set grants(MapBuilder<String, NovelistDomainAuthRole>? grants) =>
      _$this._grants = grants;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  String? _name;
  String? get name => _$this._name;
  set name(String? name) => _$this._name = name;

  bool? _revoked;
  bool? get revoked => _$this._revoked;
  set revoked(bool? revoked) => _$this._revoked = revoked;

  NovelistDomainAuthRole? _role;
  NovelistDomainAuthRole? get role => _$this._role;
  set role(NovelistDomainAuthRole? role) => _$this._role = role;

  String? _token;
  String? get token => _$this._token;
  set token(String? token) => _$this._token = token;

  TokenCreatedBuilder() {
    TokenCreated._defaults(this);
  }

  TokenCreatedBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _adultContent = $v.adultContent;
      _adultContentAt = $v.adultContentAt;
      _agent = $v.agent;
      _createdAt = $v.createdAt;
      _expiresAt = $v.expiresAt;
      _grants = $v.grants.toBuilder();
      _id = $v.id;
      _name = $v.name;
      _revoked = $v.revoked;
      _role = $v.role;
      _token = $v.token;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(TokenCreated other) {
    _$v = other as _$TokenCreated;
  }

  @override
  void update(void Function(TokenCreatedBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  TokenCreated build() => _build();

  _$TokenCreated _build() {
    _$TokenCreated _$result;
    try {
      _$result = _$v ??
          _$TokenCreated._(
            adultContent: BuiltValueNullFieldError.checkNotNull(
                adultContent, r'TokenCreated', 'adultContent'),
            adultContentAt: adultContentAt,
            agent: BuiltValueNullFieldError.checkNotNull(
                agent, r'TokenCreated', 'agent'),
            createdAt: createdAt,
            expiresAt: expiresAt,
            grants: grants.build(),
            id: BuiltValueNullFieldError.checkNotNull(
                id, r'TokenCreated', 'id'),
            name: BuiltValueNullFieldError.checkNotNull(
                name, r'TokenCreated', 'name'),
            revoked: BuiltValueNullFieldError.checkNotNull(
                revoked, r'TokenCreated', 'revoked'),
            role: BuiltValueNullFieldError.checkNotNull(
                role, r'TokenCreated', 'role'),
            token: BuiltValueNullFieldError.checkNotNull(
                token, r'TokenCreated', 'token'),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'grants';
        grants.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'TokenCreated', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
