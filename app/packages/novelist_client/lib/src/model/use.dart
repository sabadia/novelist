//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'use.g.dart';

/// A character uses a body part or an item, for example ``right_hand``.
///
/// Properties:
/// * [character] 
/// * [uses] 
@BuiltValue()
abstract class Use implements Built<Use, UseBuilder> {
  @BuiltValueField(wireName: r'character')
  String get character;

  @BuiltValueField(wireName: r'uses')
  String get uses;

  Use._();

  factory Use([void updates(UseBuilder b)]) = _$Use;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(UseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<Use> get serializer => _$UseSerializer();
}

class _$UseSerializer implements PrimitiveSerializer<Use> {
  @override
  final Iterable<Type> types = const [Use, _$Use];

  @override
  final String wireName = r'Use';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    Use object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'character';
    yield serializers.serialize(
      object.character,
      specifiedType: const FullType(String),
    );
    yield r'uses';
    yield serializers.serialize(
      object.uses,
      specifiedType: const FullType(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    Use object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required UseBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'character':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.character = valueDes;
          break;
        case r'uses':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.uses = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  Use deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = UseBuilder();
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


