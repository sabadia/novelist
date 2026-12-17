//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:novelist_client/src/model/author.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'scene_view.g.dart';

/// SceneView
///
/// Properties:
/// * [author] 
/// * [brief] 
/// * [chapterId] 
/// * [heat] - How much of the scene the page shows, from 0 (none) to 4 (the peak of the story); null for none planned. An explicit novel's writer is told it.
/// * [id] 
/// * [ordinal] 
/// * [revisionId] - Head revision of the prose; null before any.
/// * [stale] - An edit to an earlier scene may have left this one out of step.
/// * [version] 
/// * [words] 
@BuiltValue()
abstract class SceneView implements Built<SceneView, SceneViewBuilder> {
  @BuiltValueField(wireName: r'author')
  Author? get author;
  // enum authorEnum {  model,  human,  };

  @BuiltValueField(wireName: r'brief')
  String get brief;

  @BuiltValueField(wireName: r'chapter_id')
  String get chapterId;

  /// How much of the scene the page shows, from 0 (none) to 4 (the peak of the story); null for none planned. An explicit novel's writer is told it.
  @BuiltValueField(wireName: r'heat')
  int? get heat;

  @BuiltValueField(wireName: r'id')
  String get id;

  @BuiltValueField(wireName: r'ordinal')
  int get ordinal;

  /// Head revision of the prose; null before any.
  @BuiltValueField(wireName: r'revision_id')
  String? get revisionId;

  /// An edit to an earlier scene may have left this one out of step.
  @BuiltValueField(wireName: r'stale')
  bool? get stale;

  @BuiltValueField(wireName: r'version')
  int get version;

  @BuiltValueField(wireName: r'words')
  int get words;

  SceneView._();

  factory SceneView([void updates(SceneViewBuilder b)]) = _$SceneView;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(SceneViewBuilder b) => b
      ..stale = false;

  @BuiltValueSerializer(custom: true)
  static Serializer<SceneView> get serializer => _$SceneViewSerializer();
}

class _$SceneViewSerializer implements PrimitiveSerializer<SceneView> {
  @override
  final Iterable<Type> types = const [SceneView, _$SceneView];

  @override
  final String wireName = r'SceneView';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    SceneView object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'author';
    yield object.author == null ? null : serializers.serialize(
      object.author,
      specifiedType: const FullType.nullable(Author),
    );
    yield r'brief';
    yield serializers.serialize(
      object.brief,
      specifiedType: const FullType(String),
    );
    yield r'chapter_id';
    yield serializers.serialize(
      object.chapterId,
      specifiedType: const FullType(String),
    );
    yield r'heat';
    yield object.heat == null ? null : serializers.serialize(
      object.heat,
      specifiedType: const FullType.nullable(int),
    );
    yield r'id';
    yield serializers.serialize(
      object.id,
      specifiedType: const FullType(String),
    );
    yield r'ordinal';
    yield serializers.serialize(
      object.ordinal,
      specifiedType: const FullType(int),
    );
    yield r'revision_id';
    yield object.revisionId == null ? null : serializers.serialize(
      object.revisionId,
      specifiedType: const FullType.nullable(String),
    );
    if (object.stale != null) {
      yield r'stale';
      yield serializers.serialize(
        object.stale,
        specifiedType: const FullType(bool),
      );
    }
    yield r'version';
    yield serializers.serialize(
      object.version,
      specifiedType: const FullType(int),
    );
    yield r'words';
    yield serializers.serialize(
      object.words,
      specifiedType: const FullType(int),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    SceneView object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required SceneViewBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'author':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(Author),
          ) as Author?;
          if (valueDes == null) continue;
          result.author = valueDes;
          break;
        case r'brief':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.brief = valueDes;
          break;
        case r'chapter_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.chapterId = valueDes;
          break;
        case r'heat':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(int),
          ) as int?;
          if (valueDes == null) continue;
          result.heat = valueDes;
          break;
        case r'id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.id = valueDes;
          break;
        case r'ordinal':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.ordinal = valueDes;
          break;
        case r'revision_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.revisionId = valueDes;
          break;
        case r'stale':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(bool),
          ) as bool?;
          if (valueDes == null) continue;
          result.stale = valueDes;
          break;
        case r'version':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.version = valueDes;
          break;
        case r'words':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.words = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  SceneView deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = SceneViewBuilder();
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


