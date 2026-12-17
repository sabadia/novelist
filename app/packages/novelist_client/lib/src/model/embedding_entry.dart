//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'embedding_entry.g.dart';

/// EmbeddingEntry
///
/// Properties:
/// * [dimension] - Must be 1024, the width of the vector column.
/// * [model] 
/// * [providerId] 
/// * [uncensored] - Let an explicit novel use vector recall. Without it such a novel runs without recall.
@BuiltValue()
abstract class EmbeddingEntry implements Built<EmbeddingEntry, EmbeddingEntryBuilder> {
  /// Must be 1024, the width of the vector column.
  @BuiltValueField(wireName: r'dimension')
  int? get dimension;

  @BuiltValueField(wireName: r'model')
  String get model;

  @BuiltValueField(wireName: r'provider_id')
  String get providerId;

  /// Let an explicit novel use vector recall. Without it such a novel runs without recall.
  @BuiltValueField(wireName: r'uncensored')
  bool? get uncensored;

  EmbeddingEntry._();

  factory EmbeddingEntry([void updates(EmbeddingEntryBuilder b)]) = _$EmbeddingEntry;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(EmbeddingEntryBuilder b) => b
      ..dimension = 1024
      ..uncensored = false;

  @BuiltValueSerializer(custom: true)
  static Serializer<EmbeddingEntry> get serializer => _$EmbeddingEntrySerializer();
}

class _$EmbeddingEntrySerializer implements PrimitiveSerializer<EmbeddingEntry> {
  @override
  final Iterable<Type> types = const [EmbeddingEntry, _$EmbeddingEntry];

  @override
  final String wireName = r'EmbeddingEntry';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    EmbeddingEntry object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.dimension != null) {
      yield r'dimension';
      yield serializers.serialize(
        object.dimension,
        specifiedType: const FullType(int),
      );
    }
    yield r'model';
    yield serializers.serialize(
      object.model,
      specifiedType: const FullType(String),
    );
    yield r'provider_id';
    yield serializers.serialize(
      object.providerId,
      specifiedType: const FullType(String),
    );
    if (object.uncensored != null) {
      yield r'uncensored';
      yield serializers.serialize(
        object.uncensored,
        specifiedType: const FullType(bool),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    EmbeddingEntry object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required EmbeddingEntryBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'dimension':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(int),
          ) as int?;
          if (valueDes == null) continue;
          result.dimension = valueDes;
          break;
        case r'model':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.model = valueDes;
          break;
        case r'provider_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.providerId = valueDes;
          break;
        case r'uncensored':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(bool),
          ) as bool?;
          if (valueDes == null) continue;
          result.uncensored = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  EmbeddingEntry deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = EmbeddingEntryBuilder();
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


