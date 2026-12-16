//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:novelist_client/src/model/tier.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'tier_models.g.dart';

/// TierModels
///
/// Properties:
/// * [models] - `provider/model`, in the order they are tried.
/// * [tier] 
@BuiltValue()
abstract class TierModels implements Built<TierModels, TierModelsBuilder> {
  /// `provider/model`, in the order they are tried.
  @BuiltValueField(wireName: r'models')
  BuiltList<String> get models;

  @BuiltValueField(wireName: r'tier')
  Tier get tier;
  // enum tierEnum {  premium,  standard,  economy,  local,  };

  TierModels._();

  factory TierModels([void updates(TierModelsBuilder b)]) = _$TierModels;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(TierModelsBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<TierModels> get serializer => _$TierModelsSerializer();
}

class _$TierModelsSerializer implements PrimitiveSerializer<TierModels> {
  @override
  final Iterable<Type> types = const [TierModels, _$TierModels];

  @override
  final String wireName = r'TierModels';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    TierModels object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'models';
    yield serializers.serialize(
      object.models,
      specifiedType: const FullType(BuiltList, [FullType(String)]),
    );
    yield r'tier';
    yield serializers.serialize(
      object.tier,
      specifiedType: const FullType(Tier),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    TierModels object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required TierModelsBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'models':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(String)]),
          ) as BuiltList<String>;
          result.models.replace(valueDes);
          break;
        case r'tier':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(Tier),
          ) as Tier;
          result.tier = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  TierModels deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = TierModelsBuilder();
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


