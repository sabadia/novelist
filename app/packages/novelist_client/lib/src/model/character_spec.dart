//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'character_spec.g.dart';

/// CharacterSpec
///
/// Properties:
/// * [age] 
/// * [aliases] 
/// * [description] 
/// * [name] 
@BuiltValue()
abstract class CharacterSpec implements Built<CharacterSpec, CharacterSpecBuilder> {
  @BuiltValueField(wireName: r'age')
  int? get age;

  @BuiltValueField(wireName: r'aliases')
  BuiltList<String>? get aliases;

  @BuiltValueField(wireName: r'description')
  String get description;

  @BuiltValueField(wireName: r'name')
  String get name;

  CharacterSpec._();

  factory CharacterSpec([void updates(CharacterSpecBuilder b)]) = _$CharacterSpec;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(CharacterSpecBuilder b) => b
      ..aliases = ListBuilder();

  @BuiltValueSerializer(custom: true)
  static Serializer<CharacterSpec> get serializer => _$CharacterSpecSerializer();
}

class _$CharacterSpecSerializer implements PrimitiveSerializer<CharacterSpec> {
  @override
  final Iterable<Type> types = const [CharacterSpec, _$CharacterSpec];

  @override
  final String wireName = r'CharacterSpec';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    CharacterSpec object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.age != null) {
      yield r'age';
      yield serializers.serialize(
        object.age,
        specifiedType: const FullType.nullable(int),
      );
    }
    if (object.aliases != null) {
      yield r'aliases';
      yield serializers.serialize(
        object.aliases,
        specifiedType: const FullType(BuiltList, [FullType(String)]),
      );
    }
    yield r'description';
    yield serializers.serialize(
      object.description,
      specifiedType: const FullType(String),
    );
    yield r'name';
    yield serializers.serialize(
      object.name,
      specifiedType: const FullType(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    CharacterSpec object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required CharacterSpecBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'age':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(int),
          ) as int?;
          if (valueDes == null) continue;
          result.age = valueDes;
          break;
        case r'aliases':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(BuiltList, [FullType(String)]),
          ) as BuiltList<String>?;
          if (valueDes == null) continue;
          result.aliases.replace(valueDes);
          break;
        case r'description':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.description = valueDes;
          break;
        case r'name':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.name = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  CharacterSpec deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = CharacterSpecBuilder();
    final serializedList = (serialized as Iterable<Object?>).toList();
    final unhandled = <Object?>[];
    _deserializeProperties(
      serializers,
      serialized,
      specifiedType: specifiedType,
      serializedList: serializedList,
      unhandled: unhandled,
      result: result,
    );
    return result.build();
  }
}


