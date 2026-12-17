//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'model_entry.g.dart';

/// One model in a tier's chain. The first is tried first; the rest are the fallbacks.
///
/// Properties:
/// * [batchCostFactor] 
/// * [inputUsdPerMtok] 
/// * [model] 
/// * [outputUsdPerMtok] 
/// * [priceRef] - `provider:model` in the price catalogue, for a gateway model whose own name is not in it. Give it, or both rates, or the model cannot be priced.
/// * [providerId] - The provider connection that serves it.
/// * [reasoningInOutput] - Whether the provider's output count already includes thinking tokens; null means unknown, and thinking tokens are then added (it can only over-count).
/// * [structuredOutput] - `prompted` for a model that ignores tool calls (OpenAI-compatible and Ollama connections only).
/// * [uncensored] - Your statement that the provider allows this model to read and write explicit fiction. An explicit novel runs only on such entries.
@BuiltValue()
abstract class ModelEntry implements Built<ModelEntry, ModelEntryBuilder> {
  @BuiltValueField(wireName: r'batch_cost_factor')
  String? get batchCostFactor;

  @BuiltValueField(wireName: r'input_usd_per_mtok')
  String? get inputUsdPerMtok;

  @BuiltValueField(wireName: r'model')
  String get model;

  @BuiltValueField(wireName: r'output_usd_per_mtok')
  String? get outputUsdPerMtok;

  /// `provider:model` in the price catalogue, for a gateway model whose own name is not in it. Give it, or both rates, or the model cannot be priced.
  @BuiltValueField(wireName: r'price_ref')
  String? get priceRef;

  /// The provider connection that serves it.
  @BuiltValueField(wireName: r'provider_id')
  String get providerId;

  /// Whether the provider's output count already includes thinking tokens; null means unknown, and thinking tokens are then added (it can only over-count).
  @BuiltValueField(wireName: r'reasoning_in_output')
  bool? get reasoningInOutput;

  /// `prompted` for a model that ignores tool calls (OpenAI-compatible and Ollama connections only).
  @BuiltValueField(wireName: r'structured_output')
  ModelEntryStructuredOutputEnum? get structuredOutput;
  // enum structuredOutputEnum {  tool,  prompted,  };

  /// Your statement that the provider allows this model to read and write explicit fiction. An explicit novel runs only on such entries.
  @BuiltValueField(wireName: r'uncensored')
  bool? get uncensored;

  ModelEntry._();

  factory ModelEntry([void updates(ModelEntryBuilder b)]) = _$ModelEntry;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ModelEntryBuilder b) => b
      ..batchCostFactor = '1'
      ..structuredOutput = ModelEntryStructuredOutputEnum.valueOf('tool')
      ..uncensored = false;

  @BuiltValueSerializer(custom: true)
  static Serializer<ModelEntry> get serializer => _$ModelEntrySerializer();
}

class _$ModelEntrySerializer implements PrimitiveSerializer<ModelEntry> {
  @override
  final Iterable<Type> types = const [ModelEntry, _$ModelEntry];

  @override
  final String wireName = r'ModelEntry';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ModelEntry object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.batchCostFactor != null) {
      yield r'batch_cost_factor';
      yield serializers.serialize(
        object.batchCostFactor,
        specifiedType: const FullType(String),
      );
    }
    if (object.inputUsdPerMtok != null) {
      yield r'input_usd_per_mtok';
      yield serializers.serialize(
        object.inputUsdPerMtok,
        specifiedType: const FullType.nullable(String),
      );
    }
    yield r'model';
    yield serializers.serialize(
      object.model,
      specifiedType: const FullType(String),
    );
    if (object.outputUsdPerMtok != null) {
      yield r'output_usd_per_mtok';
      yield serializers.serialize(
        object.outputUsdPerMtok,
        specifiedType: const FullType.nullable(String),
      );
    }
    if (object.priceRef != null) {
      yield r'price_ref';
      yield serializers.serialize(
        object.priceRef,
        specifiedType: const FullType.nullable(String),
      );
    }
    yield r'provider_id';
    yield serializers.serialize(
      object.providerId,
      specifiedType: const FullType(String),
    );
    if (object.reasoningInOutput != null) {
      yield r'reasoning_in_output';
      yield serializers.serialize(
        object.reasoningInOutput,
        specifiedType: const FullType.nullable(bool),
      );
    }
    if (object.structuredOutput != null) {
      yield r'structured_output';
      yield serializers.serialize(
        object.structuredOutput,
        specifiedType: const FullType(ModelEntryStructuredOutputEnum),
      );
    }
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
    ModelEntry object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ModelEntryBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'batch_cost_factor':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.batchCostFactor = valueDes;
          break;
        case r'input_usd_per_mtok':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.inputUsdPerMtok = valueDes;
          break;
        case r'model':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.model = valueDes;
          break;
        case r'output_usd_per_mtok':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.outputUsdPerMtok = valueDes;
          break;
        case r'price_ref':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.priceRef = valueDes;
          break;
        case r'provider_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.providerId = valueDes;
          break;
        case r'reasoning_in_output':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(bool),
          ) as bool?;
          if (valueDes == null) continue;
          result.reasoningInOutput = valueDes;
          break;
        case r'structured_output':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(ModelEntryStructuredOutputEnum),
          ) as ModelEntryStructuredOutputEnum?;
          if (valueDes == null) continue;
          result.structuredOutput = valueDes;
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
  ModelEntry deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ModelEntryBuilder();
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


/// `prompted` for a model that ignores tool calls (OpenAI-compatible and Ollama connections only).
class ModelEntryStructuredOutputEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'tool')
  static const ModelEntryStructuredOutputEnum tool = _$modelEntryStructuredOutputEnum_tool;
  @BuiltValueEnumConst(wireName: r'prompted')
  static const ModelEntryStructuredOutputEnum prompted = _$modelEntryStructuredOutputEnum_prompted;

  static Serializer<ModelEntryStructuredOutputEnum> get serializer => _$modelEntryStructuredOutputEnumSerializer;

  const ModelEntryStructuredOutputEnum._(String name): super(name);

  static BuiltSet<ModelEntryStructuredOutputEnum> get values => _$modelEntryStructuredOutputEnumValues;
  static ModelEntryStructuredOutputEnum valueOf(String name) => _$modelEntryStructuredOutputEnumValueOf(name);
}

