//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'word_range.g.dart';

/// Words per chapter. Given in the wrong order, the two numbers are put right: the schema cannot say \"high is at least low\", so the range is made true instead of refused.
///
/// Properties:
/// * [high] 
/// * [low] 
@BuiltValue()
abstract class WordRange implements Built<WordRange, WordRangeBuilder> {
  @BuiltValueField(wireName: r'high')
  int get high;

  @BuiltValueField(wireName: r'low')
  int get low;

  WordRange._();

  factory WordRange([void updates(WordRangeBuilder b)]) = _$WordRange;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(WordRangeBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<WordRange> get serializer => _$WordRangeSerializer();
}

class _$WordRangeSerializer implements PrimitiveSerializer<WordRange> {
  @override
  final Iterable<Type> types = const [WordRange, _$WordRange];

  @override
  final String wireName = r'WordRange';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    WordRange object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'high';
    yield serializers.serialize(
      object.high,
      specifiedType: const FullType(int),
    );
    yield r'low';
    yield serializers.serialize(
      object.low,
      specifiedType: const FullType(int),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    WordRange object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required WordRangeBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'high':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.high = valueDes;
          break;
        case r'low':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.low = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  WordRange deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = WordRangeBuilder();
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


