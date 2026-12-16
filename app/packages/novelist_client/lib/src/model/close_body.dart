//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'close_body.g.dart';

/// CloseBody
///
/// Properties:
/// * [at] - The scene it stops holding at (exclusive).
@BuiltValue()
abstract class CloseBody implements Built<CloseBody, CloseBodyBuilder> {
  /// The scene it stops holding at (exclusive).
  @BuiltValueField(wireName: r'at')
  int get at;

  CloseBody._();

  factory CloseBody([void updates(CloseBodyBuilder b)]) = _$CloseBody;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(CloseBodyBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<CloseBody> get serializer => _$CloseBodySerializer();
}

class _$CloseBodySerializer implements PrimitiveSerializer<CloseBody> {
  @override
  final Iterable<Type> types = const [CloseBody, _$CloseBody];

  @override
  final String wireName = r'CloseBody';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    CloseBody object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'at';
    yield serializers.serialize(
      object.at,
      specifiedType: const FullType(int),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    CloseBody object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required CloseBodyBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'at':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.at = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  CloseBody deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = CloseBodyBuilder();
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


