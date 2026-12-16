//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:novelist_client/src/model/assertion_kind.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'assertion_create.g.dart';

/// AssertionCreate
///
/// Properties:
/// * [kind] 
/// * [knownTo] - The characters who know it; null: everyone.
/// * [objectEntity] - The entity it points to.
/// * [objectValue] - A literal value, when it points to no entity.
/// * [predicate] - What is said of the subject, in lower snake case, for example `located_at`.
/// * [storyTime] 
/// * [subject] - The entity it is about.
/// * [validFrom] - The scene it starts to hold at.
/// * [validTo] - The scene it stops holding at.
@BuiltValue()
abstract class AssertionCreate implements Built<AssertionCreate, AssertionCreateBuilder> {
  @BuiltValueField(wireName: r'kind')
  AssertionKind? get kind;
  // enum kindEnum {  fact,  belief,  plan,  rule,  foreshadow,  };

  /// The characters who know it; null: everyone.
  @BuiltValueField(wireName: r'known_to')
  BuiltList<String>? get knownTo;

  /// The entity it points to.
  @BuiltValueField(wireName: r'object_entity')
  String? get objectEntity;

  /// A literal value, when it points to no entity.
  @BuiltValueField(wireName: r'object_value')
  String? get objectValue;

  /// What is said of the subject, in lower snake case, for example `located_at`.
  @BuiltValueField(wireName: r'predicate')
  String get predicate;

  @BuiltValueField(wireName: r'story_time')
  int? get storyTime;

  /// The entity it is about.
  @BuiltValueField(wireName: r'subject')
  String get subject;

  /// The scene it starts to hold at.
  @BuiltValueField(wireName: r'valid_from')
  int? get validFrom;

  /// The scene it stops holding at.
  @BuiltValueField(wireName: r'valid_to')
  int? get validTo;

  AssertionCreate._();

  factory AssertionCreate([void updates(AssertionCreateBuilder b)]) = _$AssertionCreate;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AssertionCreateBuilder b) => b
      ..kind = AssertionKind.fact
      ..validFrom = 0;

  @BuiltValueSerializer(custom: true)
  static Serializer<AssertionCreate> get serializer => _$AssertionCreateSerializer();
}

class _$AssertionCreateSerializer implements PrimitiveSerializer<AssertionCreate> {
  @override
  final Iterable<Type> types = const [AssertionCreate, _$AssertionCreate];

  @override
  final String wireName = r'AssertionCreate';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    AssertionCreate object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.kind != null) {
      yield r'kind';
      yield serializers.serialize(
        object.kind,
        specifiedType: const FullType(AssertionKind),
      );
    }
    if (object.knownTo != null) {
      yield r'known_to';
      yield serializers.serialize(
        object.knownTo,
        specifiedType: const FullType.nullable(BuiltList, [FullType(String)]),
      );
    }
    if (object.objectEntity != null) {
      yield r'object_entity';
      yield serializers.serialize(
        object.objectEntity,
        specifiedType: const FullType.nullable(String),
      );
    }
    if (object.objectValue != null) {
      yield r'object_value';
      yield serializers.serialize(
        object.objectValue,
        specifiedType: const FullType.nullable(String),
      );
    }
    yield r'predicate';
    yield serializers.serialize(
      object.predicate,
      specifiedType: const FullType(String),
    );
    if (object.storyTime != null) {
      yield r'story_time';
      yield serializers.serialize(
        object.storyTime,
        specifiedType: const FullType.nullable(int),
      );
    }
    yield r'subject';
    yield serializers.serialize(
      object.subject,
      specifiedType: const FullType(String),
    );
    if (object.validFrom != null) {
      yield r'valid_from';
      yield serializers.serialize(
        object.validFrom,
        specifiedType: const FullType(int),
      );
    }
    if (object.validTo != null) {
      yield r'valid_to';
      yield serializers.serialize(
        object.validTo,
        specifiedType: const FullType.nullable(int),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    AssertionCreate object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required AssertionCreateBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'kind':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(AssertionKind),
          ) as AssertionKind?;
          if (valueDes == null) continue;
          result.kind = valueDes;
          break;
        case r'known_to':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(BuiltList, [FullType(String)]),
          ) as BuiltList<String>?;
          if (valueDes == null) continue;
          result.knownTo.replace(valueDes);
          break;
        case r'object_entity':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.objectEntity = valueDes;
          break;
        case r'object_value':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.objectValue = valueDes;
          break;
        case r'predicate':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.predicate = valueDes;
          break;
        case r'story_time':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(int),
          ) as int?;
          if (valueDes == null) continue;
          result.storyTime = valueDes;
          break;
        case r'subject':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.subject = valueDes;
          break;
        case r'valid_from':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(int),
          ) as int?;
          if (valueDes == null) continue;
          result.validFrom = valueDes;
          break;
        case r'valid_to':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(int),
          ) as int?;
          if (valueDes == null) continue;
          result.validTo = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  AssertionCreate deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AssertionCreateBuilder();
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


