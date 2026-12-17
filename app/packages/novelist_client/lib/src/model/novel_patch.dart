//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:novelist_client/src/model/content_profile.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'novel_patch.g.dart';

/// NovelPatch
///
/// Properties:
/// * [arcs] 
/// * [content] - Lanes can change at any time. The genre and rating are fixed once the story bible exists, and the minimum age can only go up.
/// * [premise] 
/// * [styleGuide] 
/// * [title] 
/// * [worldRules] 
@BuiltValue()
abstract class NovelPatch implements Built<NovelPatch, NovelPatchBuilder> {
  @BuiltValueField(wireName: r'arcs')
  BuiltList<String>? get arcs;

  /// Lanes can change at any time. The genre and rating are fixed once the story bible exists, and the minimum age can only go up.
  @BuiltValueField(wireName: r'content')
  ContentProfile? get content;

  @BuiltValueField(wireName: r'premise')
  String? get premise;

  @BuiltValueField(wireName: r'style_guide')
  String? get styleGuide;

  @BuiltValueField(wireName: r'title')
  String? get title;

  @BuiltValueField(wireName: r'world_rules')
  BuiltList<String>? get worldRules;

  NovelPatch._();

  factory NovelPatch([void updates(NovelPatchBuilder b)]) = _$NovelPatch;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(NovelPatchBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<NovelPatch> get serializer => _$NovelPatchSerializer();
}

class _$NovelPatchSerializer implements PrimitiveSerializer<NovelPatch> {
  @override
  final Iterable<Type> types = const [NovelPatch, _$NovelPatch];

  @override
  final String wireName = r'NovelPatch';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    NovelPatch object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.arcs != null) {
      yield r'arcs';
      yield serializers.serialize(
        object.arcs,
        specifiedType: const FullType.nullable(BuiltList, [FullType(String)]),
      );
    }
    if (object.content != null) {
      yield r'content';
      yield serializers.serialize(
        object.content,
        specifiedType: const FullType.nullable(ContentProfile),
      );
    }
    if (object.premise != null) {
      yield r'premise';
      yield serializers.serialize(
        object.premise,
        specifiedType: const FullType.nullable(String),
      );
    }
    if (object.styleGuide != null) {
      yield r'style_guide';
      yield serializers.serialize(
        object.styleGuide,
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
    if (object.worldRules != null) {
      yield r'world_rules';
      yield serializers.serialize(
        object.worldRules,
        specifiedType: const FullType.nullable(BuiltList, [FullType(String)]),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    NovelPatch object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required NovelPatchBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'arcs':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(BuiltList, [FullType(String)]),
          ) as BuiltList<String>?;
          if (valueDes == null) continue;
          result.arcs.replace(valueDes);
          break;
        case r'content':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(ContentProfile),
          ) as ContentProfile?;
          if (valueDes == null) continue;
          result.content.replace(valueDes);
          break;
        case r'premise':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.premise = valueDes;
          break;
        case r'style_guide':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.styleGuide = valueDes;
          break;
        case r'title':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.title = valueDes;
          break;
        case r'world_rules':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(BuiltList, [FullType(String)]),
          ) as BuiltList<String>?;
          if (valueDes == null) continue;
          result.worldRules.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  NovelPatch deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = NovelPatchBuilder();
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


