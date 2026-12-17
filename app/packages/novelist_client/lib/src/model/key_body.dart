//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'key_body.g.dart';

/// KeyBody
///
/// Properties:
/// * [apiKey] - The provider's key. It is never shown again.
@BuiltValue()
abstract class KeyBody implements Built<KeyBody, KeyBodyBuilder> {
  /// The provider's key. It is never shown again.
  @BuiltValueField(wireName: r'api_key')
  String get apiKey;

  KeyBody._();

  factory KeyBody([void updates(KeyBodyBuilder b)]) = _$KeyBody;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(KeyBodyBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<KeyBody> get serializer => _$KeyBodySerializer();
}

class _$KeyBodySerializer implements PrimitiveSerializer<KeyBody> {
  @override
  final Iterable<Type> types = const [KeyBody, _$KeyBody];

  @override
  final String wireName = r'KeyBody';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    KeyBody object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'api_key';
    yield serializers.serialize(
      object.apiKey,
      specifiedType: const FullType(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    KeyBody object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required KeyBodyBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'api_key':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.apiKey = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  KeyBody deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = KeyBodyBuilder();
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


