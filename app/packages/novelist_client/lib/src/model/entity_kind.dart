//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'entity_kind.g.dart';

class EntityKind extends EnumClass {

  @BuiltValueEnumConst(wireName: r'character')
  static const EntityKind character = _$character;
  @BuiltValueEnumConst(wireName: r'location')
  static const EntityKind location = _$location;
  @BuiltValueEnumConst(wireName: r'item')
  static const EntityKind item = _$item;
  @BuiltValueEnumConst(wireName: r'group')
  static const EntityKind group = _$group;

  static Serializer<EntityKind> get serializer => _$entityKindSerializer;

  const EntityKind._(String name): super(name);

  static BuiltSet<EntityKind> get values => _$values;
  static EntityKind valueOf(String name) => _$valueOf(name);
}

/// Optionally, enum_class can generate a mixin to go with your enum for use
/// with Angular. It exposes your enum constants as getters. So, if you mix it
/// in to your Dart component class, the values become available to the
/// corresponding Angular template.
///
/// Trigger mixin generation by writing a line like this one next to your enum.
abstract class EntityKindMixin = Object with _$EntityKindMixin;

