//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'scene_plan.g.dart';

/// ScenePlan
///
/// Properties:
/// * [beats] 
/// * [goal] 
/// * [pov] 
@BuiltValue()
abstract class ScenePlan implements Built<ScenePlan, ScenePlanBuilder> {
  @BuiltValueField(wireName: r'beats')
  BuiltList<String> get beats;

  @BuiltValueField(wireName: r'goal')
  String get goal;

  @BuiltValueField(wireName: r'pov')
  String get pov;

  ScenePlan._();

  factory ScenePlan([void updates(ScenePlanBuilder b)]) = _$ScenePlan;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ScenePlanBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ScenePlan> get serializer => _$ScenePlanSerializer();
}

class _$ScenePlanSerializer implements PrimitiveSerializer<ScenePlan> {
  @override
  final Iterable<Type> types = const [ScenePlan, _$ScenePlan];

  @override
  final String wireName = r'ScenePlan';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ScenePlan object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'beats';
    yield serializers.serialize(
      object.beats,
      specifiedType: const FullType(BuiltList, [FullType(String)]),
    );
    yield r'goal';
    yield serializers.serialize(
      object.goal,
      specifiedType: const FullType(String),
    );
    yield r'pov';
    yield serializers.serialize(
      object.pov,
      specifiedType: const FullType(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    ScenePlan object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ScenePlanBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'beats':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(String)]),
          ) as BuiltList<String>;
          result.beats.replace(valueDes);
          break;
        case r'goal':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.goal = valueDes;
          break;
        case r'pov':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.pov = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  ScenePlan deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ScenePlanBuilder();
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


