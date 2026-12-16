//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:novelist_client/src/model/chapter_view.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'outline.g.dart';

/// Outline
///
/// Properties:
/// * [chapters] 
@BuiltValue()
abstract class Outline implements Built<Outline, OutlineBuilder> {
  @BuiltValueField(wireName: r'chapters')
  BuiltList<ChapterView> get chapters;

  Outline._();

  factory Outline([void updates(OutlineBuilder b)]) = _$Outline;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(OutlineBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<Outline> get serializer => _$OutlineSerializer();
}

class _$OutlineSerializer implements PrimitiveSerializer<Outline> {
  @override
  final Iterable<Type> types = const [Outline, _$Outline];

  @override
  final String wireName = r'Outline';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    Outline object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'chapters';
    yield serializers.serialize(
      object.chapters,
      specifiedType: const FullType(BuiltList, [FullType(ChapterView)]),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    Outline object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required OutlineBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'chapters':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(ChapterView)]),
          ) as BuiltList<ChapterView>;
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
  Outline deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = OutlineBuilder();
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


