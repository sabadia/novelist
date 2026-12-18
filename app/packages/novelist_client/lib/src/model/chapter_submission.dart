//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'chapter_submission.g.dart';

/// A chapter as an outside agent outlines it. The rule that ``scene_heat`` has a level per scene cannot be written in the contract, so the route checks it.
///
/// Properties:
/// * [sceneHeat] 
/// * [scenes] 
/// * [summary] 
/// * [title] 
@BuiltValue()
abstract class ChapterSubmission implements Built<ChapterSubmission, ChapterSubmissionBuilder> {
  @BuiltValueField(wireName: r'scene_heat')
  BuiltList<int>? get sceneHeat;

  @BuiltValueField(wireName: r'scenes')
  BuiltList<String> get scenes;

  @BuiltValueField(wireName: r'summary')
  String get summary;

  @BuiltValueField(wireName: r'title')
  String get title;

  ChapterSubmission._();

  factory ChapterSubmission([void updates(ChapterSubmissionBuilder b)]) = _$ChapterSubmission;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ChapterSubmissionBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ChapterSubmission> get serializer => _$ChapterSubmissionSerializer();
}

class _$ChapterSubmissionSerializer implements PrimitiveSerializer<ChapterSubmission> {
  @override
  final Iterable<Type> types = const [ChapterSubmission, _$ChapterSubmission];

  @override
  final String wireName = r'ChapterSubmission';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ChapterSubmission object, {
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
    ChapterSubmission object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ChapterSubmissionBuilder result,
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
  ChapterSubmission deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ChapterSubmissionBuilder();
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


