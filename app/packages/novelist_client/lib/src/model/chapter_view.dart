//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:novelist_client/src/model/scene_summary.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'chapter_view.g.dart';

/// ChapterView
///
/// Properties:
/// * [id] 
/// * [ordinal] 
/// * [outline] 
/// * [scenes] 
/// * [summary] 
/// * [summaryStale] - The summary was written before an edit to a scene in this chapter or earlier that may change it.
/// * [title] 
/// * [version] 
@BuiltValue()
abstract class ChapterView implements Built<ChapterView, ChapterViewBuilder> {
  @BuiltValueField(wireName: r'id')
  String get id;

  @BuiltValueField(wireName: r'ordinal')
  int get ordinal;

  @BuiltValueField(wireName: r'outline')
  String get outline;

  @BuiltValueField(wireName: r'scenes')
  BuiltList<SceneSummary> get scenes;

  @BuiltValueField(wireName: r'summary')
  String get summary;

  /// The summary was written before an edit to a scene in this chapter or earlier that may change it.
  @BuiltValueField(wireName: r'summary_stale')
  bool? get summaryStale;

  @BuiltValueField(wireName: r'title')
  String get title;

  @BuiltValueField(wireName: r'version')
  int get version;

  ChapterView._();

  factory ChapterView([void updates(ChapterViewBuilder b)]) = _$ChapterView;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ChapterViewBuilder b) => b
      ..summaryStale = false;

  @BuiltValueSerializer(custom: true)
  static Serializer<ChapterView> get serializer => _$ChapterViewSerializer();
}

class _$ChapterViewSerializer implements PrimitiveSerializer<ChapterView> {
  @override
  final Iterable<Type> types = const [ChapterView, _$ChapterView];

  @override
  final String wireName = r'ChapterView';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ChapterView object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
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
    yield r'outline';
    yield serializers.serialize(
      object.outline,
      specifiedType: const FullType(String),
    );
    yield r'scenes';
    yield serializers.serialize(
      object.scenes,
      specifiedType: const FullType(BuiltList, [FullType(SceneSummary)]),
    );
    yield r'summary';
    yield serializers.serialize(
      object.summary,
      specifiedType: const FullType(String),
    );
    if (object.summaryStale != null) {
      yield r'summary_stale';
      yield serializers.serialize(
        object.summaryStale,
        specifiedType: const FullType(bool),
      );
    }
    yield r'title';
    yield serializers.serialize(
      object.title,
      specifiedType: const FullType(String),
    );
    yield r'version';
    yield serializers.serialize(
      object.version,
      specifiedType: const FullType(int),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    ChapterView object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ChapterViewBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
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
        case r'outline':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.outline = valueDes;
          break;
        case r'scenes':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(SceneSummary)]),
          ) as BuiltList<SceneSummary>;
          result.scenes.replace(valueDes);
          break;
        case r'summary':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.summary = valueDes;
          break;
        case r'summary_stale':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(bool),
          ) as bool?;
          if (valueDes == null) continue;
          result.summaryStale = valueDes;
          break;
        case r'title':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.title = valueDes;
          break;
        case r'version':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.version = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  ChapterView deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ChapterViewBuilder();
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


