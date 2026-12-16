//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:novelist_client/src/model/cause_view.dart';
import 'package:novelist_client/src/model/reason_view.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'stale_scene_view.g.dart';

/// StaleSceneView
///
/// Properties:
/// * [causedBy] 
/// * [chapterId] 
/// * [ordinal] 
/// * [reasons] 
/// * [sceneId] 
@BuiltValue()
abstract class StaleSceneView implements Built<StaleSceneView, StaleSceneViewBuilder> {
  @BuiltValueField(wireName: r'caused_by')
  BuiltList<CauseView> get causedBy;

  @BuiltValueField(wireName: r'chapter_id')
  String get chapterId;

  @BuiltValueField(wireName: r'ordinal')
  int get ordinal;

  @BuiltValueField(wireName: r'reasons')
  BuiltList<ReasonView> get reasons;

  @BuiltValueField(wireName: r'scene_id')
  String get sceneId;

  StaleSceneView._();

  factory StaleSceneView([void updates(StaleSceneViewBuilder b)]) = _$StaleSceneView;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(StaleSceneViewBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<StaleSceneView> get serializer => _$StaleSceneViewSerializer();
}

class _$StaleSceneViewSerializer implements PrimitiveSerializer<StaleSceneView> {
  @override
  final Iterable<Type> types = const [StaleSceneView, _$StaleSceneView];

  @override
  final String wireName = r'StaleSceneView';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    StaleSceneView object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'caused_by';
    yield serializers.serialize(
      object.causedBy,
      specifiedType: const FullType(BuiltList, [FullType(CauseView)]),
    );
    yield r'chapter_id';
    yield serializers.serialize(
      object.chapterId,
      specifiedType: const FullType(String),
    );
    yield r'ordinal';
    yield serializers.serialize(
      object.ordinal,
      specifiedType: const FullType(int),
    );
    yield r'reasons';
    yield serializers.serialize(
      object.reasons,
      specifiedType: const FullType(BuiltList, [FullType(ReasonView)]),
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
    StaleSceneView object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required StaleSceneViewBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'caused_by':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(CauseView)]),
          ) as BuiltList<CauseView>;
          result.causedBy.replace(valueDes);
          break;
        case r'chapter_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.chapterId = valueDes;
          break;
        case r'ordinal':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.ordinal = valueDes;
          break;
        case r'reasons':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(ReasonView)]),
          ) as BuiltList<ReasonView>;
          result.reasons.replace(valueDes);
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
  StaleSceneView deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = StaleSceneViewBuilder();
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


