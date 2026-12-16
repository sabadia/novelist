//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'chapter_patch.g.dart';

/// ChapterPatch
///
/// Properties:
/// * [outline] 
/// * [title] 
@BuiltValue()
abstract class ChapterPatch implements Built<ChapterPatch, ChapterPatchBuilder> {
  @BuiltValueField(wireName: r'outline')
  String? get outline;

  @BuiltValueField(wireName: r'title')
  String? get title;

  ChapterPatch._();

  factory ChapterPatch([void updates(ChapterPatchBuilder b)]) = _$ChapterPatch;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ChapterPatchBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ChapterPatch> get serializer => _$ChapterPatchSerializer();
}

class _$ChapterPatchSerializer implements PrimitiveSerializer<ChapterPatch> {
  @override
  final Iterable<Type> types = const [ChapterPatch, _$ChapterPatch];

  @override
  final String wireName = r'ChapterPatch';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ChapterPatch object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.outline != null) {
      yield r'outline';
      yield serializers.serialize(
        object.outline,
        specifiedType: const FullType.nullable(String),
      );
    }
    if (object.title != null) {
      yield r'title';
      yield serializers.serialize(
        object.title,
        specifiedType: const FullType.nullable(String),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    ChapterPatch object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ChapterPatchBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'outline':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.outline = valueDes;
          break;
        case r'title':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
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
  ChapterPatch deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ChapterPatchBuilder();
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


