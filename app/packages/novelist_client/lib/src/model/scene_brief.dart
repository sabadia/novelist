//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:novelist_client/src/model/task.dart';
import 'package:built_collection/built_collection.dart';
import 'package:novelist_client/src/model/entity_ref.dart';
import 'package:built_value/json_object.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'scene_brief.g.dart';

/// SceneBrief
///
/// Properties:
/// * [addendum] 
/// * [chapterOutline] 
/// * [chapterTitle] 
/// * [entities] 
/// * [hasProse] 
/// * [headRevisionId] - Send as If-Match when you write the scene.
/// * [heat] 
/// * [language] 
/// * [ordinal] 
/// * [plan] - The planner's task. Answer with a ScenePlan.
/// * [planSchema] 
/// * [sceneBrief] 
/// * [sceneId] 
@BuiltValue()
abstract class SceneBrief implements Built<SceneBrief, SceneBriefBuilder> {
  @BuiltValueField(wireName: r'addendum')
  String get addendum;

  @BuiltValueField(wireName: r'chapter_outline')
  String get chapterOutline;

  @BuiltValueField(wireName: r'chapter_title')
  String get chapterTitle;

  @BuiltValueField(wireName: r'entities')
  BuiltList<EntityRef> get entities;

  @BuiltValueField(wireName: r'has_prose')
  bool get hasProse;

  /// Send as If-Match when you write the scene.
  @BuiltValueField(wireName: r'head_revision_id')
  String? get headRevisionId;

  @BuiltValueField(wireName: r'heat')
  int? get heat;

  @BuiltValueField(wireName: r'language')
  String get language;

  @BuiltValueField(wireName: r'ordinal')
  int get ordinal;

  /// The planner's task. Answer with a ScenePlan.
  @BuiltValueField(wireName: r'plan')
  Task get plan;

  @BuiltValueField(wireName: r'plan_schema')
  BuiltMap<String, JsonObject?> get planSchema;

  @BuiltValueField(wireName: r'scene_brief')
  String get sceneBrief;

  @BuiltValueField(wireName: r'scene_id')
  String get sceneId;

  SceneBrief._();

  factory SceneBrief([void updates(SceneBriefBuilder b)]) = _$SceneBrief;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(SceneBriefBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<SceneBrief> get serializer => _$SceneBriefSerializer();
}

class _$SceneBriefSerializer implements PrimitiveSerializer<SceneBrief> {
  @override
  final Iterable<Type> types = const [SceneBrief, _$SceneBrief];

  @override
  final String wireName = r'SceneBrief';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    SceneBrief object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'addendum';
    yield serializers.serialize(
      object.addendum,
      specifiedType: const FullType(String),
    );
    yield r'chapter_outline';
    yield serializers.serialize(
      object.chapterOutline,
      specifiedType: const FullType(String),
    );
    yield r'chapter_title';
    yield serializers.serialize(
      object.chapterTitle,
      specifiedType: const FullType(String),
    );
    yield r'entities';
    yield serializers.serialize(
      object.entities,
      specifiedType: const FullType(BuiltList, [FullType(EntityRef)]),
    );
    yield r'has_prose';
    yield serializers.serialize(
      object.hasProse,
      specifiedType: const FullType(bool),
    );
    yield r'head_revision_id';
    yield object.headRevisionId == null ? null : serializers.serialize(
      object.headRevisionId,
      specifiedType: const FullType.nullable(String),
    );
    yield r'heat';
    yield object.heat == null ? null : serializers.serialize(
      object.heat,
      specifiedType: const FullType.nullable(int),
    );
    yield r'language';
    yield serializers.serialize(
      object.language,
      specifiedType: const FullType(String),
    );
    yield r'ordinal';
    yield serializers.serialize(
      object.ordinal,
      specifiedType: const FullType(int),
    );
    yield r'plan';
    yield serializers.serialize(
      object.plan,
      specifiedType: const FullType(Task),
    );
    yield r'plan_schema';
    yield serializers.serialize(
      object.planSchema,
      specifiedType: const FullType(BuiltMap, [FullType(String), FullType.nullable(JsonObject)]),
    );
    yield r'scene_brief';
    yield serializers.serialize(
      object.sceneBrief,
      specifiedType: const FullType(String),
    );
    yield r'scene_id';
    yield serializers.serialize(
      object.sceneId,
      specifiedType: const FullType(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    SceneBrief object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required SceneBriefBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'addendum':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.addendum = valueDes;
          break;
        case r'chapter_outline':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.chapterOutline = valueDes;
          break;
        case r'chapter_title':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.chapterTitle = valueDes;
          break;
        case r'entities':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(EntityRef)]),
          ) as BuiltList<EntityRef>;
          result.entities.replace(valueDes);
          break;
        case r'has_prose':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.hasProse = valueDes;
          break;
        case r'head_revision_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.headRevisionId = valueDes;
          break;
        case r'heat':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(int),
          ) as int?;
          if (valueDes == null) continue;
          result.heat = valueDes;
          break;
        case r'language':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.language = valueDes;
          break;
        case r'ordinal':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.ordinal = valueDes;
          break;
        case r'plan':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(Task),
          ) as Task;
          result.plan.replace(valueDes);
          break;
        case r'plan_schema':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltMap, [FullType(String), FullType.nullable(JsonObject)]),
          ) as BuiltMap<String, JsonObject?>;
          result.planSchema.replace(valueDes);
          break;
        case r'scene_brief':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.sceneBrief = valueDes;
          break;
        case r'scene_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.sceneId = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  SceneBrief deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = SceneBriefBuilder();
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


