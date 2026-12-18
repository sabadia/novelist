//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'summary_stored.g.dart';

/// SummaryStored
///
/// Properties:
/// * [chapterId] 
@BuiltValue()
abstract class SummaryStored implements Built<SummaryStored, SummaryStoredBuilder> {
  @BuiltValueField(wireName: r'chapter_id')
  String get chapterId;

  SummaryStored._();

  factory SummaryStored([void updates(SummaryStoredBuilder b)]) = _$SummaryStored;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(SummaryStoredBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<SummaryStored> get serializer => _$SummaryStoredSerializer();
}

class _$SummaryStoredSerializer implements PrimitiveSerializer<SummaryStored> {
  @override
  final Iterable<Type> types = const [SummaryStored, _$SummaryStored];

  @override
  final String wireName = r'SummaryStored';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    SummaryStored object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'chapter_id';
    yield serializers.serialize(
      object.chapterId,
      specifiedType: const FullType(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    SummaryStored object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required SummaryStoredBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'chapter_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.chapterId = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  SummaryStored deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = SummaryStoredBuilder();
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


