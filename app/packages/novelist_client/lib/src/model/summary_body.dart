//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'summary_body.g.dart';

/// SummaryBody
///
/// Properties:
/// * [summary] - The chapter in a short paragraph.
@BuiltValue()
abstract class SummaryBody implements Built<SummaryBody, SummaryBodyBuilder> {
  /// The chapter in a short paragraph.
  @BuiltValueField(wireName: r'summary')
  String get summary;

  SummaryBody._();

  factory SummaryBody([void updates(SummaryBodyBuilder b)]) = _$SummaryBody;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(SummaryBodyBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<SummaryBody> get serializer => _$SummaryBodySerializer();
}

class _$SummaryBodySerializer implements PrimitiveSerializer<SummaryBody> {
  @override
  final Iterable<Type> types = const [SummaryBody, _$SummaryBody];

  @override
  final String wireName = r'SummaryBody';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    SummaryBody object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'summary';
    yield serializers.serialize(
      object.summary,
      specifiedType: const FullType(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    SummaryBody object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required SummaryBodyBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'summary':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.summary = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  SummaryBody deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = SummaryBodyBuilder();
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


