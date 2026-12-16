//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'repair_request.g.dart';

/// RepairRequest
///
/// Properties:
/// * [budgetUsd] 
/// * [sceneIds] - Only these scenes. Default: every stale scene.
@BuiltValue()
abstract class RepairRequest implements Built<RepairRequest, RepairRequestBuilder> {
  @BuiltValueField(wireName: r'budget_usd')
  String? get budgetUsd;

  /// Only these scenes. Default: every stale scene.
  @BuiltValueField(wireName: r'scene_ids')
  BuiltList<String>? get sceneIds;

  RepairRequest._();

  factory RepairRequest([void updates(RepairRequestBuilder b)]) = _$RepairRequest;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(RepairRequestBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<RepairRequest> get serializer => _$RepairRequestSerializer();
}

class _$RepairRequestSerializer implements PrimitiveSerializer<RepairRequest> {
  @override
  final Iterable<Type> types = const [RepairRequest, _$RepairRequest];

  @override
  final String wireName = r'RepairRequest';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    RepairRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.budgetUsd != null) {
      yield r'budget_usd';
      yield serializers.serialize(
        object.budgetUsd,
        specifiedType: const FullType.nullable(String),
      );
    }
    if (object.sceneIds != null) {
      yield r'scene_ids';
      yield serializers.serialize(
        object.sceneIds,
        specifiedType: const FullType.nullable(BuiltList, [FullType(String)]),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    RepairRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required RepairRequestBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'budget_usd':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.budgetUsd = valueDes;
          break;
        case r'scene_ids':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(BuiltList, [FullType(String)]),
          ) as BuiltList<String>?;
          if (valueDes == null) continue;
          result.sceneIds.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  RepairRequest deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = RepairRequestBuilder();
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


