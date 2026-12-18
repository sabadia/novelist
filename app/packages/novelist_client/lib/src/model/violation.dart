//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:novelist_client/src/model/violation_code.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'violation.g.dart';

/// One broken continuity rule. Ids only: no prose.
///
/// Properties:
/// * [assertionIds] 
/// * [character] 
/// * [code] 
/// * [message] 
@BuiltValue()
abstract class Violation implements Built<Violation, ViolationBuilder> {
  @BuiltValueField(wireName: r'assertion_ids')
  BuiltList<String>? get assertionIds;

  @BuiltValueField(wireName: r'character')
  String? get character;

  @BuiltValueField(wireName: r'code')
  ViolationCode get code;
  // enum codeEnum {  continuity.character_dead,  continuity.character_absent,  continuity.location_mismatch,  continuity.injury_contradicted,  continuity.timeline_order,  continuity.knowledge_leak,  continuity.unknown_assertion,  continuity.canon_conflict,  };

  @BuiltValueField(wireName: r'message')
  String get message;

  Violation._();

  factory Violation([void updates(ViolationBuilder b)]) = _$Violation;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ViolationBuilder b) => b
      ..assertionIds = ListBuilder();

  @BuiltValueSerializer(custom: true)
  static Serializer<Violation> get serializer => _$ViolationSerializer();
}

class _$ViolationSerializer implements PrimitiveSerializer<Violation> {
  @override
  final Iterable<Type> types = const [Violation, _$Violation];

  @override
  final String wireName = r'Violation';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    Violation object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.assertionIds != null) {
      yield r'assertion_ids';
      yield serializers.serialize(
        object.assertionIds,
        specifiedType: const FullType(BuiltList, [FullType(String)]),
      );
    }
    if (object.character != null) {
      yield r'character';
      yield serializers.serialize(
        object.character,
        specifiedType: const FullType.nullable(String),
      );
    }
    yield r'code';
    yield serializers.serialize(
      object.code,
      specifiedType: const FullType(ViolationCode),
    );
    yield r'message';
    yield serializers.serialize(
      object.message,
      specifiedType: const FullType(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    Violation object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ViolationBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'assertion_ids':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(BuiltList, [FullType(String)]),
          ) as BuiltList<String>?;
          if (valueDes == null) continue;
          result.assertionIds.replace(valueDes);
          break;
        case r'character':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.character = valueDes;
          break;
        case r'code':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(ViolationCode),
          ) as ViolationCode;
          result.code = valueDes;
          break;
        case r'message':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.message = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  Violation deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ViolationBuilder();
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


