//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'scene_create.g.dart';

/// SceneCreate
///
/// Properties:
/// * [brief] 
/// * [heat] - How much of the scene the page shows, from 0 (none) to 4 (the peak of the story); null for none planned. An explicit novel's writer is told it.
@BuiltValue()
abstract class SceneCreate implements Built<SceneCreate, SceneCreateBuilder> {
  @BuiltValueField(wireName: r'brief')
  String? get brief;

  /// How much of the scene the page shows, from 0 (none) to 4 (the peak of the story); null for none planned. An explicit novel's writer is told it.
  @BuiltValueField(wireName: r'heat')
  int? get heat;

  SceneCreate._();

  factory SceneCreate([void updates(SceneCreateBuilder b)]) = _$SceneCreate;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(SceneCreateBuilder b) => b
      ..brief = '';

  @BuiltValueSerializer(custom: true)
  static Serializer<SceneCreate> get serializer => _$SceneCreateSerializer();
}

class _$SceneCreateSerializer implements PrimitiveSerializer<SceneCreate> {
  @override
  final Iterable<Type> types = const [SceneCreate, _$SceneCreate];

  @override
  final String wireName = r'SceneCreate';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    SceneCreate object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.brief != null) {
      yield r'brief';
      yield serializers.serialize(
        object.brief,
        specifiedType: const FullType(String),
      );
    }
    if (object.heat != null) {
      yield r'heat';
      yield serializers.serialize(
        object.heat,
        specifiedType: const FullType.nullable(int),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    SceneCreate object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required SceneCreateBuilder result,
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
        case r'heat':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(int),
          ) as int?;
          if (valueDes == null) continue;
          result.heat = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  SceneCreate deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = SceneCreateBuilder();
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


