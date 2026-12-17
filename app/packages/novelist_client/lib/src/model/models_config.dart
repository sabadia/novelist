//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:novelist_client/src/model/model_entry.dart';
import 'package:novelist_client/src/model/embedding_entry.dart';
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'models_config.g.dart';

/// The whole model configuration. It replaces the ``models.toml`` file while one is saved.
///
/// Properties:
/// * [classifier] - The optional safety classifier: an entry that must be marked uncensored, since it reads the same text as the writer.
/// * [embedding] 
/// * [tiers] - The chain of each tier; a tier with no entry is not configured.
@BuiltValue()
abstract class ModelsConfig implements Built<ModelsConfig, ModelsConfigBuilder> {
  /// The optional safety classifier: an entry that must be marked uncensored, since it reads the same text as the writer.
  @BuiltValueField(wireName: r'classifier')
  ModelEntry? get classifier;

  @BuiltValueField(wireName: r'embedding')
  EmbeddingEntry? get embedding;

  /// The chain of each tier; a tier with no entry is not configured.
  @BuiltValueField(wireName: r'tiers')
  BuiltMap<String, BuiltList<ModelEntry>>? get tiers;

  ModelsConfig._();

  factory ModelsConfig([void updates(ModelsConfigBuilder b)]) = _$ModelsConfig;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ModelsConfigBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ModelsConfig> get serializer => _$ModelsConfigSerializer();
}

class _$ModelsConfigSerializer implements PrimitiveSerializer<ModelsConfig> {
  @override
  final Iterable<Type> types = const [ModelsConfig, _$ModelsConfig];

  @override
  final String wireName = r'ModelsConfig';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ModelsConfig object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.classifier != null) {
      yield r'classifier';
      yield serializers.serialize(
        object.classifier,
        specifiedType: const FullType.nullable(ModelEntry),
      );
    }
    if (object.embedding != null) {
      yield r'embedding';
      yield serializers.serialize(
        object.embedding,
        specifiedType: const FullType.nullable(EmbeddingEntry),
      );
    }
    if (object.tiers != null) {
      yield r'tiers';
      yield serializers.serialize(
        object.tiers,
        specifiedType: const FullType(BuiltMap, [FullType(String), FullType(BuiltList, [FullType(ModelEntry)])]),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    ModelsConfig object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ModelsConfigBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'classifier':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(ModelEntry),
          ) as ModelEntry?;
          if (valueDes == null) continue;
          result.classifier.replace(valueDes);
          break;
        case r'embedding':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(EmbeddingEntry),
          ) as EmbeddingEntry?;
          if (valueDes == null) continue;
          result.embedding.replace(valueDes);
          break;
        case r'tiers':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(BuiltMap, [FullType(String), FullType(BuiltList, [FullType(ModelEntry)])]),
          ) as BuiltMap<String, BuiltList<ModelEntry>>?;
          if (valueDes == null) continue;
          result.tiers.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  ModelsConfig deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ModelsConfigBuilder();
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


