// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'entity_create.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$EntityCreate extends EntityCreate {
  @override
  final BuiltList<String>? aliases;
  @override
  final String? description;
  @override
  final EntityKind kind;
  @override
  final String name;

  factory _$EntityCreate([void Function(EntityCreateBuilder)? updates]) =>
      (EntityCreateBuilder()..update(updates))._build();

  _$EntityCreate._(
      {this.aliases, this.description, required this.kind, required this.name})
      : super._();
  @override
  EntityCreate rebuild(void Function(EntityCreateBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  EntityCreateBuilder toBuilder() => EntityCreateBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is EntityCreate &&
        aliases == other.aliases &&
        description == other.description &&
        kind == other.kind &&
        name == other.name;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, aliases.hashCode);
    _$hash = $jc(_$hash, description.hashCode);
    _$hash = $jc(_$hash, kind.hashCode);
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'EntityCreate')
          ..add('aliases', aliases)
          ..add('description', description)
          ..add('kind', kind)
          ..add('name', name))
        .toString();
  }
}

class EntityCreateBuilder
    implements Builder<EntityCreate, EntityCreateBuilder> {
  _$EntityCreate? _$v;

  ListBuilder<String>? _aliases;
  ListBuilder<String> get aliases => _$this._aliases ??= ListBuilder<String>();
  set aliases(ListBuilder<String>? aliases) => _$this._aliases = aliases;

  String? _description;
  String? get description => _$this._description;
  set description(String? description) => _$this._description = description;

  EntityKind? _kind;
  EntityKind? get kind => _$this._kind;
  set kind(EntityKind? kind) => _$this._kind = kind;

  String? _name;
  String? get name => _$this._name;
  set name(String? name) => _$this._name = name;

  EntityCreateBuilder() {
    EntityCreate._defaults(this);
  }

  EntityCreateBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _aliases = $v.aliases?.toBuilder();
      _description = $v.description;
      _kind = $v.kind;
      _name = $v.name;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(EntityCreate other) {
    _$v = other as _$EntityCreate;
  }

  @override
  void update(void Function(EntityCreateBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  EntityCreate build() => _build();

  _$EntityCreate _build() {
    _$EntityCreate _$result;
    try {
      _$result = _$v ??
          _$EntityCreate._(
            aliases: _aliases?.build(),
            description: description,
            kind: BuiltValueNullFieldError.checkNotNull(
                kind, r'EntityCreate', 'kind'),
            name: BuiltValueNullFieldError.checkNotNull(
                name, r'EntityCreate', 'name'),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'aliases';
        _aliases?.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'EntityCreate', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
