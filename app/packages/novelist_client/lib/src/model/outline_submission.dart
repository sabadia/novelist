//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:novelist_client/src/model/chapter_submission.dart';
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'outline_submission.g.dart';

/// The outliner's answer. Named apart from the outline the API returns.
///
/// Properties:
/// * [chapters] 
@BuiltValue()
abstract class OutlineSubmission implements Built<OutlineSubmission, OutlineSubmissionBuilder> {
  @BuiltValueField(wireName: r'chapters')
  BuiltList<ChapterSubmission> get chapters;

  OutlineSubmission._();

  factory OutlineSubmission([void updates(OutlineSubmissionBuilder b)]) = _$OutlineSubmission;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(OutlineSubmissionBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<OutlineSubmission> get serializer => _$OutlineSubmissionSerializer();
}

class _$OutlineSubmissionSerializer implements PrimitiveSerializer<OutlineSubmission> {
  @override
  final Iterable<Type> types = const [OutlineSubmission, _$OutlineSubmission];

  @override
  final String wireName = r'OutlineSubmission';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    OutlineSubmission object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'chapters';
    yield serializers.serialize(
      object.chapters,
      specifiedType: const FullType(BuiltList, [FullType(ChapterSubmission)]),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    OutlineSubmission object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required OutlineSubmissionBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'chapters':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(ChapterSubmission)]),
          ) as BuiltList<ChapterSubmission>;
          result.chapters.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  OutlineSubmission deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = OutlineSubmissionBuilder();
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


