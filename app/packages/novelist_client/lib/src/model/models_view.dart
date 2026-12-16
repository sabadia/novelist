//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:novelist_client/src/model/tier.dart';
import 'package:novelist_client/src/model/tier_models.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'models_view.g.dart';

/// ModelsView
///
/// Properties:
/// * [configured] 
/// * [defaults] 
/// * [tiers] 
@BuiltValue()
abstract class ModelsView implements Built<ModelsView, ModelsViewBuilder> {
  @BuiltValueField(wireName: r'configured')
  bool get configured;

  @BuiltValueField(wireName: r'defaults')
  BuiltMap<String, Tier> get defaults;

  @BuiltValueField(wireName: r'tiers')
  BuiltList<TierModels> get tiers;

  ModelsView._();

  factory ModelsView([void updates(ModelsViewBuilder b)]) = _$ModelsView;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ModelsViewBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ModelsView> get serializer => _$ModelsViewSerializer();
}

class _$ModelsViewSerializer implements PrimitiveSerializer<ModelsView> {
  @override
  final Iterable<Type> types = const [ModelsView, _$ModelsView];

  @override
  final String wireName = r'ModelsView';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ModelsView object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'configured';
    yield serializers.serialize(
      object.configured,
      specifiedType: const FullType(bool),
    );
    yield r'defaults';
    yield serializers.serialize(
      object.defaults,
      specifiedType: const FullType(BuiltMap, [FullType(String), FullType(Tier)]),
    );
    yield r'tiers';
    yield serializers.serialize(
      object.tiers,
      specifiedType: const FullType(BuiltList, [FullType(TierModels)]),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    ModelsView object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ModelsViewBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'configured':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.configured = valueDes;
          break;
        case r'defaults':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltMap, [FullType(String), FullType(Tier)]),
          ) as BuiltMap<String, Tier>;
          result.defaults.replace(valueDes);
          break;
        case r'tiers':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(TierModels)]),
          ) as BuiltList<TierModels>;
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
  ModelsView deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ModelsViewBuilder();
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


