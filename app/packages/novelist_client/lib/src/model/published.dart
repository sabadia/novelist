//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'published.g.dart';

/// Published
///
/// Properties:
/// * [added] 
/// * [claims] 
/// * [marked] 
/// * [ordinal] 
/// * [retracted] 
/// * [revisionId] 
/// * [sceneId] 
/// * [words] 
@BuiltValue()
abstract class Published implements Built<Published, PublishedBuilder> {
  @BuiltValueField(wireName: r'added')
  BuiltList<String> get added;

  @BuiltValueField(wireName: r'claims')
  int get claims;

  @BuiltValueField(wireName: r'marked')
  int get marked;

  @BuiltValueField(wireName: r'ordinal')
  int get ordinal;

  @BuiltValueField(wireName: r'retracted')
  BuiltList<String> get retracted;

  @BuiltValueField(wireName: r'revision_id')
  String get revisionId;

  @BuiltValueField(wireName: r'scene_id')
  String get sceneId;

  @BuiltValueField(wireName: r'words')
  int get words;

  Published._();

  factory Published([void updates(PublishedBuilder b)]) = _$Published;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(PublishedBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<Published> get serializer => _$PublishedSerializer();
}

class _$PublishedSerializer implements PrimitiveSerializer<Published> {
  @override
  final Iterable<Type> types = const [Published, _$Published];

  @override
  final String wireName = r'Published';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    Published object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'added';
    yield serializers.serialize(
      object.added,
      specifiedType: const FullType(BuiltList, [FullType(String)]),
    );
    yield r'claims';
    yield serializers.serialize(
      object.claims,
      specifiedType: const FullType(int),
    );
    yield r'marked';
    yield serializers.serialize(
      object.marked,
      specifiedType: const FullType(int),
    );
    yield r'ordinal';
    yield serializers.serialize(
      object.ordinal,
      specifiedType: const FullType(int),
    );
    yield r'retracted';
    yield serializers.serialize(
      object.retracted,
      specifiedType: const FullType(BuiltList, [FullType(String)]),
    );
    yield r'revision_id';
    yield serializers.serialize(
      object.revisionId,
      specifiedType: const FullType(String),
    );
    yield r'scene_id';
    yield serializers.serialize(
      object.sceneId,
      specifiedType: const FullType(String),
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
    Published object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required PublishedBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'added':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(String)]),
          ) as BuiltList<String>;
          result.added.replace(valueDes);
          break;
        case r'claims':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.claims = valueDes;
          break;
        case r'marked':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.marked = valueDes;
          break;
        case r'ordinal':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.ordinal = valueDes;
          break;
        case r'retracted':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(String)]),
          ) as BuiltList<String>;
          result.retracted.replace(valueDes);
          break;
        case r'revision_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.revisionId = valueDes;
          break;
        case r'scene_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.sceneId = valueDes;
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
  Published deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = PublishedBuilder();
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


