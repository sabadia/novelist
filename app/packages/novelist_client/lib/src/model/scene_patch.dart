//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'scene_patch.g.dart';

/// ScenePatch
///
/// Properties:
/// * [brief] 
@BuiltValue()
abstract class ScenePatch implements Built<ScenePatch, ScenePatchBuilder> {
  @BuiltValueField(wireName: r'brief')
  String? get brief;

  ScenePatch._();

  factory ScenePatch([void updates(ScenePatchBuilder b)]) = _$ScenePatch;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ScenePatchBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ScenePatch> get serializer => _$ScenePatchSerializer();
}

class _$ScenePatchSerializer implements PrimitiveSerializer<ScenePatch> {
  @override
  final Iterable<Type> types = const [ScenePatch, _$ScenePatch];

  @override
  final String wireName = r'ScenePatch';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ScenePatch object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.brief != null) {
      yield r'brief';
      yield serializers.serialize(
        object.brief,
        specifiedType: const FullType.nullable(String),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    ScenePatch object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ScenePatchBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'brief':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.brief = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  ScenePatch deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ScenePatchBuilder();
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


