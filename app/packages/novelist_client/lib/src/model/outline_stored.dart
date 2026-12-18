//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'outline_stored.g.dart';

/// OutlineStored
///
/// Properties:
/// * [scenes] 
@BuiltValue()
abstract class OutlineStored implements Built<OutlineStored, OutlineStoredBuilder> {
  @BuiltValueField(wireName: r'scenes')
  int get scenes;

  OutlineStored._();

  factory OutlineStored([void updates(OutlineStoredBuilder b)]) = _$OutlineStored;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(OutlineStoredBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<OutlineStored> get serializer => _$OutlineStoredSerializer();
}

class _$OutlineStoredSerializer implements PrimitiveSerializer<OutlineStored> {
  @override
  final Iterable<Type> types = const [OutlineStored, _$OutlineStored];

  @override
  final String wireName = r'OutlineStored';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    OutlineStored object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'scenes';
    yield serializers.serialize(
      object.scenes,
      specifiedType: const FullType(int),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    OutlineStored object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required OutlineStoredBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'scenes':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.scenes = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  OutlineStored deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = OutlineStoredBuilder();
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


