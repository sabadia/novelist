//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'evidence_view.g.dart';

/// EvidenceView
///
/// Properties:
/// * [end] - Code points into the revision's text, exclusive.
/// * [quote] - The cited words. Only `GET /canon/{id}` fills this.
/// * [revisionId] 
/// * [sceneId] - The revision's scene. Only `GET /canon/{id}` fills this.
/// * [sceneOrdinal] - That scene's position. Only `GET /canon/{id}` fills this.
/// * [start] - Code points into the revision's text, inclusive.
@BuiltValue()
abstract class EvidenceView implements Built<EvidenceView, EvidenceViewBuilder> {
  /// Code points into the revision's text, exclusive.
  @BuiltValueField(wireName: r'end')
  int get end;

  /// The cited words. Only `GET /canon/{id}` fills this.
  @BuiltValueField(wireName: r'quote')
  String? get quote;

  @BuiltValueField(wireName: r'revision_id')
  String get revisionId;

  /// The revision's scene. Only `GET /canon/{id}` fills this.
  @BuiltValueField(wireName: r'scene_id')
  String? get sceneId;

  /// That scene's position. Only `GET /canon/{id}` fills this.
  @BuiltValueField(wireName: r'scene_ordinal')
  int? get sceneOrdinal;

  /// Code points into the revision's text, inclusive.
  @BuiltValueField(wireName: r'start')
  int get start;

  EvidenceView._();

  factory EvidenceView([void updates(EvidenceViewBuilder b)]) = _$EvidenceView;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(EvidenceViewBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<EvidenceView> get serializer => _$EvidenceViewSerializer();
}

class _$EvidenceViewSerializer implements PrimitiveSerializer<EvidenceView> {
  @override
  final Iterable<Type> types = const [EvidenceView, _$EvidenceView];

  @override
  final String wireName = r'EvidenceView';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    EvidenceView object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'end';
    yield serializers.serialize(
      object.end,
      specifiedType: const FullType(int),
    );
    if (object.quote != null) {
      yield r'quote';
      yield serializers.serialize(
        object.quote,
        specifiedType: const FullType.nullable(String),
      );
    }
    yield r'revision_id';
    yield serializers.serialize(
      object.revisionId,
      specifiedType: const FullType(String),
    );
    if (object.sceneId != null) {
      yield r'scene_id';
      yield serializers.serialize(
        object.sceneId,
        specifiedType: const FullType.nullable(String),
      );
    }
    if (object.sceneOrdinal != null) {
      yield r'scene_ordinal';
      yield serializers.serialize(
        object.sceneOrdinal,
        specifiedType: const FullType.nullable(int),
      );
    }
    yield r'start';
    yield serializers.serialize(
      object.start,
      specifiedType: const FullType(int),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    EvidenceView object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required EvidenceViewBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'end':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.end = valueDes;
          break;
        case r'quote':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.quote = valueDes;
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
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.sceneId = valueDes;
          break;
        case r'scene_ordinal':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(int),
          ) as int?;
          if (valueDes == null) continue;
          result.sceneOrdinal = valueDes;
          break;
        case r'start':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.start = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  EvidenceView deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = EvidenceViewBuilder();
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


