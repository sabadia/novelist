//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'adult_content_body.g.dart';

/// AdultContentBody
///
/// Properties:
/// * [allowed] - Allow explicit novels for this token, or take it back.
@BuiltValue()
abstract class AdultContentBody implements Built<AdultContentBody, AdultContentBodyBuilder> {
  /// Allow explicit novels for this token, or take it back.
  @BuiltValueField(wireName: r'allowed')
  bool get allowed;

  AdultContentBody._();

  factory AdultContentBody([void updates(AdultContentBodyBuilder b)]) = _$AdultContentBody;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AdultContentBodyBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<AdultContentBody> get serializer => _$AdultContentBodySerializer();
}

class _$AdultContentBodySerializer implements PrimitiveSerializer<AdultContentBody> {
  @override
  final Iterable<Type> types = const [AdultContentBody, _$AdultContentBody];

  @override
  final String wireName = r'AdultContentBody';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    AdultContentBody object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'allowed';
    yield serializers.serialize(
      object.allowed,
      specifiedType: const FullType(bool),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    AdultContentBody object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required AdultContentBodyBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'allowed':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.allowed = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  AdultContentBody deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AdultContentBodyBuilder();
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


