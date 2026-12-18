//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'bible_stored.g.dart';

/// BibleStored
///
/// Properties:
/// * [facts] - Author facts recorded in canon.
@BuiltValue()
abstract class BibleStored implements Built<BibleStored, BibleStoredBuilder> {
  /// Author facts recorded in canon.
  @BuiltValueField(wireName: r'facts')
  int get facts;

  BibleStored._();

  factory BibleStored([void updates(BibleStoredBuilder b)]) = _$BibleStored;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(BibleStoredBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<BibleStored> get serializer => _$BibleStoredSerializer();
}

class _$BibleStoredSerializer implements PrimitiveSerializer<BibleStored> {
  @override
  final Iterable<Type> types = const [BibleStored, _$BibleStored];

  @override
  final String wireName = r'BibleStored';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    BibleStored object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'facts';
    yield serializers.serialize(
      object.facts,
      specifiedType: const FullType(int),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    BibleStored object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required BibleStoredBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'facts':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.facts = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  BibleStored deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = BibleStoredBuilder();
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


