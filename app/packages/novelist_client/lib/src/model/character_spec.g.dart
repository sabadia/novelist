// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'character_spec.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$CharacterSpec extends CharacterSpec {
  @override
  final int? age;
  @override
  final BuiltList<String>? aliases;
  @override
  final String description;
  @override
  final String name;

  factory _$CharacterSpec([void Function(CharacterSpecBuilder)? updates]) =>
      (CharacterSpecBuilder()..update(updates))._build();

  _$CharacterSpec._(
      {this.age, this.aliases, required this.description, required this.name})
      : super._();
  @override
  CharacterSpec rebuild(void Function(CharacterSpecBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  CharacterSpecBuilder toBuilder() => CharacterSpecBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is CharacterSpec &&
        age == other.age &&
        aliases == other.aliases &&
        description == other.description &&
        name == other.name;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, age.hashCode);
    _$hash = $jc(_$hash, aliases.hashCode);
    _$hash = $jc(_$hash, description.hashCode);
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'CharacterSpec')
          ..add('age', age)
          ..add('aliases', aliases)
          ..add('description', description)
          ..add('name', name))
        .toString();
  }
}

class CharacterSpecBuilder
    implements Builder<CharacterSpec, CharacterSpecBuilder> {
  _$CharacterSpec? _$v;

  int? _age;
  int? get age => _$this._age;
  set age(int? age) => _$this._age = age;

  ListBuilder<String>? _aliases;
  ListBuilder<String> get aliases => _$this._aliases ??= ListBuilder<String>();
  set aliases(ListBuilder<String>? aliases) => _$this._aliases = aliases;

  String? _description;
  String? get description => _$this._description;
  set description(String? description) => _$this._description = description;

  String? _name;
  String? get name => _$this._name;
  set name(String? name) => _$this._name = name;

  CharacterSpecBuilder() {
    CharacterSpec._defaults(this);
  }

  CharacterSpecBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _age = $v.age;
      _aliases = $v.aliases?.toBuilder();
      _description = $v.description;
      _name = $v.name;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(CharacterSpec other) {
    _$v = other as _$CharacterSpec;
  }

  @override
  void update(void Function(CharacterSpecBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  CharacterSpec build() => _build();

  _$CharacterSpec _build() {
    _$CharacterSpec _$result;
    try {
      _$result = _$v ??
          _$CharacterSpec._(
            age: age,
            aliases: _aliases?.build(),
            description: BuiltValueNullFieldError.checkNotNull(
                description, r'CharacterSpec', 'description'),
            name: BuiltValueNullFieldError.checkNotNull(
                name, r'CharacterSpec', 'name'),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'aliases';
        _aliases?.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'CharacterSpec', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
