// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'entity_kind.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const EntityKind _$character = const EntityKind._('character');
const EntityKind _$location = const EntityKind._('location');
const EntityKind _$item = const EntityKind._('item');
const EntityKind _$group = const EntityKind._('group');

EntityKind _$valueOf(String name) {
  switch (name) {
    case 'character':
      return _$character;
    case 'location':
      return _$location;
    case 'item':
      return _$item;
    case 'group':
      return _$group;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<EntityKind> _$values = BuiltSet<EntityKind>(const <EntityKind>[
  _$character,
  _$location,
  _$item,
  _$group,
]);

class _$EntityKindMeta {
  const _$EntityKindMeta();
  EntityKind get character => _$character;
  EntityKind get location => _$location;
  EntityKind get item => _$item;
  EntityKind get group => _$group;
  EntityKind valueOf(String name) => _$valueOf(name);
  BuiltSet<EntityKind> get values => _$values;
}

abstract class _$EntityKindMixin {
  // ignore: non_constant_identifier_names
  _$EntityKindMeta get EntityKind => const _$EntityKindMeta();
}

Serializer<EntityKind> _$entityKindSerializer = _$EntityKindSerializer();

class _$EntityKindSerializer implements PrimitiveSerializer<EntityKind> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'character': 'character',
    'location': 'location',
    'item': 'item',
    'group': 'group',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'character': 'character',
    'location': 'location',
    'item': 'item',
    'group': 'group',
  };

  @override
  final Iterable<Type> types = const <Type>[EntityKind];
  @override
  final String wireName = 'EntityKind';

  @override
  Object serialize(Serializers serializers, EntityKind object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  EntityKind deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      EntityKind.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
