//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'chapter_create.g.dart';

/// ChapterCreate
///
/// Properties:
/// * [outline] 
/// * [title] 
@BuiltValue()
abstract class ChapterCreate implements Built<ChapterCreate, ChapterCreateBuilder> {
  @BuiltValueField(wireName: r'outline')
  String? get outline;

  @BuiltValueField(wireName: r'title')
  String? get title;

  ChapterCreate._();

  factory ChapterCreate([void updates(ChapterCreateBuilder b)]) = _$ChapterCreate;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ChapterCreateBuilder b) => b
      ..outline = ''
      ..title = '';

  @BuiltValueSerializer(custom: true)
  static Serializer<ChapterCreate> get serializer => _$ChapterCreateSerializer();
}

class _$ChapterCreateSerializer implements PrimitiveSerializer<ChapterCreate> {
  @override
  final Iterable<Type> types = const [ChapterCreate, _$ChapterCreate];

  @override
  final String wireName = r'ChapterCreate';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ChapterCreate object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.outline != null) {
      yield r'outline';
      yield serializers.serialize(
        object.outline,
        specifiedType: const FullType(String),
      );
    }
    if (object.title != null) {
      yield r'title';
      yield serializers.serialize(
        object.title,
        specifiedType: const FullType(String),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    ChapterCreate object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ChapterCreateBuilder result,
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
  ChapterCreate deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ChapterCreateBuilder();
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


