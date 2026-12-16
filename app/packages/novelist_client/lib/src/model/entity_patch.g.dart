// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'entity_patch.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$EntityPatch extends EntityPatch {
  @override
  final BuiltList<String>? aliases;
  @override
  final String? description;
  @override
  final String? name;

  factory _$EntityPatch([void Function(EntityPatchBuilder)? updates]) =>
      (EntityPatchBuilder()..update(updates))._build();

  _$EntityPatch._({this.aliases, this.description, this.name}) : super._();
  @override
  EntityPatch rebuild(void Function(EntityPatchBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  EntityPatchBuilder toBuilder() => EntityPatchBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is EntityPatch &&
        aliases == other.aliases &&
        description == other.description &&
        name == other.name;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, aliases.hashCode);
    _$hash = $jc(_$hash, description.hashCode);
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'EntityPatch')
          ..add('aliases', aliases)
          ..add('description', description)
          ..add('name', name))
        .toString();
  }
}

class EntityPatchBuilder implements Builder<EntityPatch, EntityPatchBuilder> {
  _$EntityPatch? _$v;

  ListBuilder<String>? _aliases;
  ListBuilder<String> get aliases => _$this._aliases ??= ListBuilder<String>();
  set aliases(ListBuilder<String>? aliases) => _$this._aliases = aliases;

  String? _description;
  String? get description => _$this._description;
  set description(String? description) => _$this._description = description;

  String? _name;
  String? get name => _$this._name;
  set name(String? name) => _$this._name = name;

  EntityPatchBuilder() {
    EntityPatch._defaults(this);
  }

  EntityPatchBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _aliases = $v.aliases?.toBuilder();
      _description = $v.description;
      _name = $v.name;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(EntityPatch other) {
    _$v = other as _$EntityPatch;
  }

  @override
  void update(void Function(EntityPatchBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  EntityPatch build() => _build();

  _$EntityPatch _build() {
    _$EntityPatch _$result;
    try {
      _$result = _$v ??
          _$EntityPatch._(
            aliases: _aliases?.build(),
            description: description,
            name: name,
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'aliases';
        _aliases?.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'EntityPatch', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
