//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:novelist_client/src/model/stale_scene_view.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'impact.g.dart';

/// Impact
///
/// Properties:
/// * [chaptersWithStaleSummaries] - Chapter ids.
/// * [scenes] 
@BuiltValue()
abstract class Impact implements Built<Impact, ImpactBuilder> {
  /// Chapter ids.
  @BuiltValueField(wireName: r'chapters_with_stale_summaries')
  BuiltList<String> get chaptersWithStaleSummaries;

  @BuiltValueField(wireName: r'scenes')
  BuiltList<StaleSceneView> get scenes;

  Impact._();

  factory Impact([void updates(ImpactBuilder b)]) = _$Impact;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ImpactBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<Impact> get serializer => _$ImpactSerializer();
}

class _$ImpactSerializer implements PrimitiveSerializer<Impact> {
  @override
  final Iterable<Type> types = const [Impact, _$Impact];

  @override
  final String wireName = r'Impact';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    Impact object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'chapters_with_stale_summaries';
    yield serializers.serialize(
      object.chaptersWithStaleSummaries,
      specifiedType: const FullType(BuiltList, [FullType(String)]),
    );
    yield r'scenes';
    yield serializers.serialize(
      object.scenes,
      specifiedType: const FullType(BuiltList, [FullType(StaleSceneView)]),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    Impact object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ImpactBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'chapters_with_stale_summaries':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(String)]),
          ) as BuiltList<String>;
          result.chaptersWithStaleSummaries.replace(valueDes);
          break;
        case r'scenes':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(StaleSceneView)]),
          ) as BuiltList<StaleSceneView>;
          result.scenes.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  Impact deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ImpactBuilder();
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


