// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'entity_ref.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$EntityRef extends EntityRef {
  @override
  final BuiltList<String> aliases;
  @override
  final String id;
  @override
  final EntityKind kind;
  @override
  final String name;

  factory _$EntityRef([void Function(EntityRefBuilder)? updates]) =>
      (EntityRefBuilder()..update(updates))._build();

  _$EntityRef._(
      {required this.aliases,
      required this.id,
      required this.kind,
      required this.name})
      : super._();
  @override
  EntityRef rebuild(void Function(EntityRefBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  EntityRefBuilder toBuilder() => EntityRefBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is EntityRef &&
        aliases == other.aliases &&
        id == other.id &&
        kind == other.kind &&
        name == other.name;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, aliases.hashCode);
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, kind.hashCode);
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'EntityRef')
          ..add('aliases', aliases)
          ..add('id', id)
          ..add('kind', kind)
          ..add('name', name))
        .toString();
  }
}

class EntityRefBuilder implements Builder<EntityRef, EntityRefBuilder> {
  _$EntityRef? _$v;

  ListBuilder<String>? _aliases;
  ListBuilder<String> get aliases => _$this._aliases ??= ListBuilder<String>();
  set aliases(ListBuilder<String>? aliases) => _$this._aliases = aliases;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  EntityKind? _kind;
  EntityKind? get kind => _$this._kind;
  set kind(EntityKind? kind) => _$this._kind = kind;

  String? _name;
  String? get name => _$this._name;
  set name(String? name) => _$this._name = name;

  EntityRefBuilder() {
    EntityRef._defaults(this);
  }

  EntityRefBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _aliases = $v.aliases.toBuilder();
      _id = $v.id;
      _kind = $v.kind;
      _name = $v.name;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(EntityRef other) {
    _$v = other as _$EntityRef;
  }

  @override
  void update(void Function(EntityRefBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  EntityRef build() => _build();

  _$EntityRef _build() {
    _$EntityRef _$result;
    try {
      _$result = _$v ??
          _$EntityRef._(
            aliases: aliases.build(),
            id: BuiltValueNullFieldError.checkNotNull(id, r'EntityRef', 'id'),
            kind: BuiltValueNullFieldError.checkNotNull(
                kind, r'EntityRef', 'kind'),
            name: BuiltValueNullFieldError.checkNotNull(
                name, r'EntityRef', 'name'),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'aliases';
        aliases.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'EntityRef', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
