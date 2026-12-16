//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:novelist_client/src/model/assertion_status.dart';
import 'package:built_collection/built_collection.dart';
import 'package:novelist_client/src/model/assertion_kind.dart';
import 'package:novelist_client/src/model/origin.dart';
import 'package:novelist_client/src/model/evidence_view.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'assertion_view.g.dart';

/// AssertionView
///
/// Properties:
/// * [evidence] 
/// * [id] 
/// * [kind] 
/// * [knownTo] - Who knows it; null means everyone.
/// * [objectEntity] 
/// * [objectName] 
/// * [objectValue] 
/// * [origin] 
/// * [position] - Its place in the canon log; pass the last one as `after`.
/// * [predicate] 
/// * [status] 
/// * [storyTime] 
/// * [subject] 
/// * [subjectName] 
/// * [validFrom] 
/// * [validTo] 
@BuiltValue()
abstract class AssertionView implements Built<AssertionView, AssertionViewBuilder> {
  @BuiltValueField(wireName: r'evidence')
  BuiltList<EvidenceView> get evidence;

  @BuiltValueField(wireName: r'id')
  String get id;

  @BuiltValueField(wireName: r'kind')
  AssertionKind get kind;
  // enum kindEnum {  fact,  belief,  plan,  rule,  foreshadow,  };

  /// Who knows it; null means everyone.
  @BuiltValueField(wireName: r'known_to')
  BuiltList<String>? get knownTo;

  @BuiltValueField(wireName: r'object_entity')
  String? get objectEntity;

  @BuiltValueField(wireName: r'object_name')
  String? get objectName;

  @BuiltValueField(wireName: r'object_value')
  String? get objectValue;

  @BuiltValueField(wireName: r'origin')
  Origin get origin;
  // enum originEnum {  extracted,  author,  };

  /// Its place in the canon log; pass the last one as `after`.
  @BuiltValueField(wireName: r'position')
  int get position;

  @BuiltValueField(wireName: r'predicate')
  String get predicate;

  @BuiltValueField(wireName: r'status')
  AssertionStatus get status;
  // enum statusEnum {  active,  stale,  retracted,  };

  @BuiltValueField(wireName: r'story_time')
  int? get storyTime;

  @BuiltValueField(wireName: r'subject')
  String get subject;

  @BuiltValueField(wireName: r'subject_name')
  String? get subjectName;

  @BuiltValueField(wireName: r'valid_from')
  int get validFrom;

  @BuiltValueField(wireName: r'valid_to')
  int? get validTo;

  AssertionView._();

  factory AssertionView([void updates(AssertionViewBuilder b)]) = _$AssertionView;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AssertionViewBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<AssertionView> get serializer => _$AssertionViewSerializer();
}

class _$AssertionViewSerializer implements PrimitiveSerializer<AssertionView> {
  @override
  final Iterable<Type> types = const [AssertionView, _$AssertionView];

  @override
  final String wireName = r'AssertionView';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    AssertionView object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'evidence';
    yield serializers.serialize(
      object.evidence,
      specifiedType: const FullType(BuiltList, [FullType(EvidenceView)]),
    );
    yield r'id';
    yield serializers.serialize(
      object.id,
      specifiedType: const FullType(String),
    );
    yield r'kind';
    yield serializers.serialize(
      object.kind,
      specifiedType: const FullType(AssertionKind),
    );
    yield r'known_to';
    yield object.knownTo == null ? null : serializers.serialize(
      object.knownTo,
      specifiedType: const FullType.nullable(BuiltList, [FullType(String)]),
    );
    yield r'object_entity';
    yield object.objectEntity == null ? null : serializers.serialize(
      object.objectEntity,
      specifiedType: const FullType.nullable(String),
    );
    yield r'object_name';
    yield object.objectName == null ? null : serializers.serialize(
      object.objectName,
      specifiedType: const FullType.nullable(String),
    );
    yield r'object_value';
    yield object.objectValue == null ? null : serializers.serialize(
      object.objectValue,
      specifiedType: const FullType.nullable(String),
    );
    yield r'origin';
    yield serializers.serialize(
      object.origin,
      specifiedType: const FullType(Origin),
    );
    yield r'position';
    yield serializers.serialize(
      object.position,
      specifiedType: const FullType(int),
    );
    yield r'predicate';
    yield serializers.serialize(
      object.predicate,
      specifiedType: const FullType(String),
    );
    yield r'status';
    yield serializers.serialize(
      object.status,
      specifiedType: const FullType(AssertionStatus),
    );
    yield r'story_time';
    yield object.storyTime == null ? null : serializers.serialize(
      object.storyTime,
      specifiedType: const FullType.nullable(int),
    );
    yield r'subject';
    yield serializers.serialize(
      object.subject,
      specifiedType: const FullType(String),
    );
    yield r'subject_name';
    yield object.subjectName == null ? null : serializers.serialize(
      object.subjectName,
      specifiedType: const FullType.nullable(String),
    );
    yield r'valid_from';
    yield serializers.serialize(
      object.validFrom,
      specifiedType: const FullType(int),
    );
    yield r'valid_to';
    yield object.validTo == null ? null : serializers.serialize(
      object.validTo,
      specifiedType: const FullType.nullable(int),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    AssertionView object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required AssertionViewBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'evidence':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(EvidenceView)]),
          ) as BuiltList<EvidenceView>;
          result.evidence.replace(valueDes);
          break;
        case r'id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.id = valueDes;
          break;
        case r'kind':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(AssertionKind),
          ) as AssertionKind;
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
        case r'object_name':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.objectName = valueDes;
          break;
        case r'object_value':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.objectValue = valueDes;
          break;
        case r'origin':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(Origin),
          ) as Origin;
          result.origin = valueDes;
          break;
        case r'position':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.position = valueDes;
          break;
        case r'predicate':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.predicate = valueDes;
          break;
        case r'status':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(AssertionStatus),
          ) as AssertionStatus;
          result.status = valueDes;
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
        case r'subject_name':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.subjectName = valueDes;
          break;
        case r'valid_from':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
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
  AssertionView deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AssertionViewBuilder();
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


