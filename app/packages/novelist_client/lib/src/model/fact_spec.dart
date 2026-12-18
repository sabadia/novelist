//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'fact_spec.g.dart';

/// A hard fact the story must keep, such as an injury or a secret, in the validators' terms.  ``subject`` and ``known_to`` are character or place names from the same bible. A fact with no ``known_to`` is known to everyone; a secret lists who knows it. An injury has the predicate ``injury`` and a value like ``right_hand:lost``.
///
/// Properties:
/// * [knownTo] 
/// * [predicate] 
/// * [subject] 
/// * [value] 
@BuiltValue()
abstract class FactSpec implements Built<FactSpec, FactSpecBuilder> {
  @BuiltValueField(wireName: r'known_to')
  BuiltList<String>? get knownTo;

  @BuiltValueField(wireName: r'predicate')
  String get predicate;

  @BuiltValueField(wireName: r'subject')
  String get subject;

  @BuiltValueField(wireName: r'value')
  String get value;

  FactSpec._();

  factory FactSpec([void updates(FactSpecBuilder b)]) = _$FactSpec;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(FactSpecBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<FactSpec> get serializer => _$FactSpecSerializer();
}

class _$FactSpecSerializer implements PrimitiveSerializer<FactSpec> {
  @override
  final Iterable<Type> types = const [FactSpec, _$FactSpec];

  @override
  final String wireName = r'FactSpec';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    FactSpec object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.knownTo != null) {
      yield r'known_to';
      yield serializers.serialize(
        object.knownTo,
        specifiedType: const FullType.nullable(BuiltList, [FullType(String)]),
      );
    }
    yield r'predicate';
    yield serializers.serialize(
      object.predicate,
      specifiedType: const FullType(String),
    );
    yield r'subject';
    yield serializers.serialize(
      object.subject,
      specifiedType: const FullType(String),
    );
    yield r'value';
    yield serializers.serialize(
      object.value,
      specifiedType: const FullType(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    FactSpec object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required FactSpecBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'known_to':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(BuiltList, [FullType(String)]),
          ) as BuiltList<String>?;
          if (valueDes == null) continue;
          result.knownTo.replace(valueDes);
          break;
        case r'predicate':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.predicate = valueDes;
          break;
        case r'subject':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.subject = valueDes;
          break;
        case r'value':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.value = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  FactSpec deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = FactSpecBuilder();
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


