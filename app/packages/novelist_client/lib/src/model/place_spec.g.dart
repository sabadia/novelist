// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'place_spec.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$PlaceSpec extends PlaceSpec {
  @override
  final String description;
  @override
  final String name;

  factory _$PlaceSpec([void Function(PlaceSpecBuilder)? updates]) =>
      (PlaceSpecBuilder()..update(updates))._build();

  _$PlaceSpec._({required this.description, required this.name}) : super._();
  @override
  PlaceSpec rebuild(void Function(PlaceSpecBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  PlaceSpecBuilder toBuilder() => PlaceSpecBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is PlaceSpec &&
        description == other.description &&
        name == other.name;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, description.hashCode);
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'PlaceSpec')
          ..add('description', description)
          ..add('name', name))
        .toString();
  }
}

class PlaceSpecBuilder implements Builder<PlaceSpec, PlaceSpecBuilder> {
  _$PlaceSpec? _$v;

  String? _description;
  String? get description => _$this._description;
  set description(String? description) => _$this._description = description;

  String? _name;
  String? get name => _$this._name;
  set name(String? name) => _$this._name = name;

  PlaceSpecBuilder() {
    PlaceSpec._defaults(this);
  }

  PlaceSpecBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _description = $v.description;
      _name = $v.name;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(PlaceSpec other) {
    _$v = other as _$PlaceSpec;
  }

  @override
  void update(void Function(PlaceSpecBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  PlaceSpec build() => _build();

  _$PlaceSpec _build() {
    final _$result = _$v ??
        _$PlaceSpec._(
          description: BuiltValueNullFieldError.checkNotNull(
              description, r'PlaceSpec', 'description'),
          name:
              BuiltValueNullFieldError.checkNotNull(name, r'PlaceSpec', 'name'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
