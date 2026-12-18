//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'chapter_outline.g.dart';

/// ChapterOutline
///
/// Properties:
/// * [sceneHeat] 
/// * [scenes] 
/// * [summary] 
/// * [title] 
@BuiltValue()
abstract class ChapterOutline implements Built<ChapterOutline, ChapterOutlineBuilder> {
  @BuiltValueField(wireName: r'scene_heat')
  BuiltList<int>? get sceneHeat;

  @BuiltValueField(wireName: r'scenes')
  BuiltList<String> get scenes;

  @BuiltValueField(wireName: r'summary')
  String get summary;

  @BuiltValueField(wireName: r'title')
  String get title;

  ChapterOutline._();

  factory ChapterOutline([void updates(ChapterOutlineBuilder b)]) = _$ChapterOutline;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ChapterOutlineBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ChapterOutline> get serializer => _$ChapterOutlineSerializer();
}

class _$ChapterOutlineSerializer implements PrimitiveSerializer<ChapterOutline> {
  @override
  final Iterable<Type> types = const [ChapterOutline, _$ChapterOutline];

  @override
  final String wireName = r'ChapterOutline';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ChapterOutline object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.sceneHeat != null) {
      yield r'scene_heat';
      yield serializers.serialize(
        object.sceneHeat,
        specifiedType: const FullType.nullable(BuiltList, [FullType(int)]),
      );
    }
    yield r'scenes';
    yield serializers.serialize(
      object.scenes,
      specifiedType: const FullType(BuiltList, [FullType(String)]),
    );
    yield r'summary';
    yield serializers.serialize(
      object.summary,
      specifiedType: const FullType(String),
    );
    yield r'title';
    yield serializers.serialize(
      object.title,
      specifiedType: const FullType(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    ChapterOutline object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ChapterOutlineBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'scene_heat':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(BuiltList, [FullType(int)]),
          ) as BuiltList<int>?;
          if (valueDes == null) continue;
          result.sceneHeat.replace(valueDes);
          break;
        case r'scenes':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(String)]),
          ) as BuiltList<String>;
          result.scenes.replace(valueDes);
          break;
        case r'summary':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.summary = valueDes;
          break;
        case r'title':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.title = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  ChapterOutline deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ChapterOutlineBuilder();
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


