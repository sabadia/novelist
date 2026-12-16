// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'entity_view.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$EntityView extends EntityView {
  @override
  final BuiltList<String> aliases;
  @override
  final String description;
  @override
  final String id;
  @override
  final EntityKind kind;
  @override
  final String name;
  @override
  final String novelId;
  @override
  final int version;

  factory _$EntityView([void Function(EntityViewBuilder)? updates]) =>
      (EntityViewBuilder()..update(updates))._build();

  _$EntityView._(
      {required this.aliases,
      required this.description,
      required this.id,
      required this.kind,
      required this.name,
      required this.novelId,
      required this.version})
      : super._();
  @override
  EntityView rebuild(void Function(EntityViewBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  EntityViewBuilder toBuilder() => EntityViewBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is EntityView &&
        aliases == other.aliases &&
        description == other.description &&
        id == other.id &&
        kind == other.kind &&
        name == other.name &&
        novelId == other.novelId &&
        version == other.version;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, aliases.hashCode);
    _$hash = $jc(_$hash, description.hashCode);
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, kind.hashCode);
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jc(_$hash, novelId.hashCode);
    _$hash = $jc(_$hash, version.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'EntityView')
          ..add('aliases', aliases)
          ..add('description', description)
          ..add('id', id)
          ..add('kind', kind)
          ..add('name', name)
          ..add('novelId', novelId)
          ..add('version', version))
        .toString();
  }
}

class EntityViewBuilder implements Builder<EntityView, EntityViewBuilder> {
  _$EntityView? _$v;

  ListBuilder<String>? _aliases;
  ListBuilder<String> get aliases => _$this._aliases ??= ListBuilder<String>();
  set aliases(ListBuilder<String>? aliases) => _$this._aliases = aliases;

  String? _description;
  String? get description => _$this._description;
  set description(String? description) => _$this._description = description;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  EntityKind? _kind;
  EntityKind? get kind => _$this._kind;
  set kind(EntityKind? kind) => _$this._kind = kind;

  String? _name;
  String? get name => _$this._name;
  set name(String? name) => _$this._name = name;

  String? _novelId;
  String? get novelId => _$this._novelId;
  set novelId(String? novelId) => _$this._novelId = novelId;

  int? _version;
  int? get version => _$this._version;
  set version(int? version) => _$this._version = version;

  EntityViewBuilder() {
    EntityView._defaults(this);
  }

  EntityViewBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _aliases = $v.aliases.toBuilder();
      _description = $v.description;
      _id = $v.id;
      _kind = $v.kind;
      _name = $v.name;
      _novelId = $v.novelId;
      _version = $v.version;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(EntityView other) {
    _$v = other as _$EntityView;
  }

  @override
  void update(void Function(EntityViewBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  EntityView build() => _build();

  _$EntityView _build() {
    _$EntityView _$result;
    try {
      _$result = _$v ??
          _$EntityView._(
            aliases: aliases.build(),
            description: BuiltValueNullFieldError.checkNotNull(
                description, r'EntityView', 'description'),
            id: BuiltValueNullFieldError.checkNotNull(id, r'EntityView', 'id'),
            kind: BuiltValueNullFieldError.checkNotNull(
                kind, r'EntityView', 'kind'),
            name: BuiltValueNullFieldError.checkNotNull(
                name, r'EntityView', 'name'),
            novelId: BuiltValueNullFieldError.checkNotNull(
                novelId, r'EntityView', 'novelId'),
            version: BuiltValueNullFieldError.checkNotNull(
                version, r'EntityView', 'version'),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'aliases';
        aliases.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'EntityView', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
