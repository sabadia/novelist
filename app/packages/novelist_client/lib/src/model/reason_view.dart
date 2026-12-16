//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:novelist_client/src/model/reason_kind.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'reason_view.g.dart';

/// ReasonView
///
/// Properties:
/// * [entityId] 
/// * [entityName] - Null when the entity was since deleted.
/// * [kind] 
/// * [predicate] - The predicate of the fact that changed.
@BuiltValue()
abstract class ReasonView implements Built<ReasonView, ReasonViewBuilder> {
  @BuiltValueField(wireName: r'entity_id')
  String get entityId;

  /// Null when the entity was since deleted.
  @BuiltValueField(wireName: r'entity_name')
  String? get entityName;

  @BuiltValueField(wireName: r'kind')
  ReasonKind get kind;
  // enum kindEnum {  changed_fact,  mentions_entity,  };

  /// The predicate of the fact that changed.
  @BuiltValueField(wireName: r'predicate')
  String? get predicate;

  ReasonView._();

  factory ReasonView([void updates(ReasonViewBuilder b)]) = _$ReasonView;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ReasonViewBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ReasonView> get serializer => _$ReasonViewSerializer();
}

class _$ReasonViewSerializer implements PrimitiveSerializer<ReasonView> {
  @override
  final Iterable<Type> types = const [ReasonView, _$ReasonView];

  @override
  final String wireName = r'ReasonView';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ReasonView object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'entity_id';
    yield serializers.serialize(
      object.entityId,
      specifiedType: const FullType(String),
    );
    yield r'entity_name';
    yield object.entityName == null ? null : serializers.serialize(
      object.entityName,
      specifiedType: const FullType.nullable(String),
    );
    yield r'kind';
    yield serializers.serialize(
      object.kind,
      specifiedType: const FullType(ReasonKind),
    );
    yield r'predicate';
    yield object.predicate == null ? null : serializers.serialize(
      object.predicate,
      specifiedType: const FullType.nullable(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    ReasonView object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ReasonViewBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'entity_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.entityId = valueDes;
          break;
        case r'entity_name':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.entityName = valueDes;
          break;
        case r'kind':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(ReasonKind),
          ) as ReasonKind;
          result.kind = valueDes;
          break;
        case r'predicate':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.predicate = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  ReasonView deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ReasonViewBuilder();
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


