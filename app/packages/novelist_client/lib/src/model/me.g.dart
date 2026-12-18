// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'me.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$Me extends Me {
  @override
  final bool adultContent;
  @override
  final bool agent;
  @override
  final BuiltMap<String, NovelistDomainAuthRole> grants;
  @override
  final String name;
  @override
  final NovelistDomainAuthRole role;
  @override
  final String tokenId;

  factory _$Me([void Function(MeBuilder)? updates]) =>
      (MeBuilder()..update(updates))._build();

  _$Me._(
      {required this.adultContent,
      required this.agent,
      required this.grants,
      required this.name,
      required this.role,
      required this.tokenId})
      : super._();
  @override
  Me rebuild(void Function(MeBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  MeBuilder toBuilder() => MeBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is Me &&
        adultContent == other.adultContent &&
        agent == other.agent &&
        grants == other.grants &&
        name == other.name &&
        role == other.role &&
        tokenId == other.tokenId;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, adultContent.hashCode);
    _$hash = $jc(_$hash, agent.hashCode);
    _$hash = $jc(_$hash, grants.hashCode);
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jc(_$hash, role.hashCode);
    _$hash = $jc(_$hash, tokenId.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'Me')
          ..add('adultContent', adultContent)
          ..add('agent', agent)
          ..add('grants', grants)
          ..add('name', name)
          ..add('role', role)
          ..add('tokenId', tokenId))
        .toString();
  }
}

class MeBuilder implements Builder<Me, MeBuilder> {
  _$Me? _$v;

  bool? _adultContent;
  bool? get adultContent => _$this._adultContent;
  set adultContent(bool? adultContent) => _$this._adultContent = adultContent;

  bool? _agent;
  bool? get agent => _$this._agent;
  set agent(bool? agent) => _$this._agent = agent;

  MapBuilder<String, NovelistDomainAuthRole>? _grants;
  MapBuilder<String, NovelistDomainAuthRole> get grants =>
      _$this._grants ??= MapBuilder<String, NovelistDomainAuthRole>();
  set grants(MapBuilder<String, NovelistDomainAuthRole>? grants) =>
      _$this._grants = grants;

  String? _name;
  String? get name => _$this._name;
  set name(String? name) => _$this._name = name;

  NovelistDomainAuthRole? _role;
  NovelistDomainAuthRole? get role => _$this._role;
  set role(NovelistDomainAuthRole? role) => _$this._role = role;

  String? _tokenId;
  String? get tokenId => _$this._tokenId;
  set tokenId(String? tokenId) => _$this._tokenId = tokenId;

  MeBuilder() {
    Me._defaults(this);
  }

  MeBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _adultContent = $v.adultContent;
      _agent = $v.agent;
      _grants = $v.grants.toBuilder();
      _name = $v.name;
      _role = $v.role;
      _tokenId = $v.tokenId;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(Me other) {
    _$v = other as _$Me;
  }

  @override
  void update(void Function(MeBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  Me build() => _build();

  _$Me _build() {
    _$Me _$result;
    try {
      _$result = _$v ??
          _$Me._(
            adultContent: BuiltValueNullFieldError.checkNotNull(
                adultContent, r'Me', 'adultContent'),
            agent: BuiltValueNullFieldError.checkNotNull(agent, r'Me', 'agent'),
            grants: grants.build(),
            name: BuiltValueNullFieldError.checkNotNull(name, r'Me', 'name'),
            role: BuiltValueNullFieldError.checkNotNull(role, r'Me', 'role'),
            tokenId: BuiltValueNullFieldError.checkNotNull(
                tokenId, r'Me', 'tokenId'),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'grants';
        grants.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(r'Me', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
