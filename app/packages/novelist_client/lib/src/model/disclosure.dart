//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'disclosure.g.dart';

/// A character states, or acts on, a fact that canon already holds.
///
/// Properties:
/// * [assertionId] 
/// * [character] 
/// * [learnedHere] 
@BuiltValue()
abstract class Disclosure implements Built<Disclosure, DisclosureBuilder> {
  @BuiltValueField(wireName: r'assertion_id')
  String get assertionId;

  @BuiltValueField(wireName: r'character')
  String get character;

  @BuiltValueField(wireName: r'learned_here')
  bool? get learnedHere;

  Disclosure._();

  factory Disclosure([void updates(DisclosureBuilder b)]) = _$Disclosure;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(DisclosureBuilder b) => b
      ..learnedHere = false;

  @BuiltValueSerializer(custom: true)
  static Serializer<Disclosure> get serializer => _$DisclosureSerializer();
}

class _$DisclosureSerializer implements PrimitiveSerializer<Disclosure> {
  @override
  final Iterable<Type> types = const [Disclosure, _$Disclosure];

  @override
  final String wireName = r'Disclosure';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    Disclosure object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'assertion_id';
    yield serializers.serialize(
      object.assertionId,
      specifiedType: const FullType(String),
    );
    yield r'character';
    yield serializers.serialize(
      object.character,
      specifiedType: const FullType(String),
    );
    if (object.learnedHere != null) {
      yield r'learned_here';
      yield serializers.serialize(
        object.learnedHere,
        specifiedType: const FullType(bool),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    Disclosure object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required DisclosureBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'assertion_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.assertionId = valueDes;
          break;
        case r'character':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.character = valueDes;
          break;
        case r'learned_here':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(bool),
          ) as bool?;
          if (valueDes == null) continue;
          result.learnedHere = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  Disclosure deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = DisclosureBuilder();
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


