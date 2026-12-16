//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'role_usage_view.g.dart';

/// RoleUsageView
///
/// Properties:
/// * [calls] 
/// * [inFlightUsd] 
/// * [inputTokens] 
/// * [outputTokens] 
/// * [role] 
/// * [settledUsd] 
/// * [unresolvedUsd] 
@BuiltValue()
abstract class RoleUsageView implements Built<RoleUsageView, RoleUsageViewBuilder> {
  @BuiltValueField(wireName: r'calls')
  int get calls;

  @BuiltValueField(wireName: r'in_flight_usd')
  String get inFlightUsd;

  @BuiltValueField(wireName: r'input_tokens')
  int get inputTokens;

  @BuiltValueField(wireName: r'output_tokens')
  int get outputTokens;

  @BuiltValueField(wireName: r'role')
  String get role;

  @BuiltValueField(wireName: r'settled_usd')
  String get settledUsd;

  @BuiltValueField(wireName: r'unresolved_usd')
  String get unresolvedUsd;

  RoleUsageView._();

  factory RoleUsageView([void updates(RoleUsageViewBuilder b)]) = _$RoleUsageView;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(RoleUsageViewBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<RoleUsageView> get serializer => _$RoleUsageViewSerializer();
}

class _$RoleUsageViewSerializer implements PrimitiveSerializer<RoleUsageView> {
  @override
  final Iterable<Type> types = const [RoleUsageView, _$RoleUsageView];

  @override
  final String wireName = r'RoleUsageView';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    RoleUsageView object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'calls';
    yield serializers.serialize(
      object.calls,
      specifiedType: const FullType(int),
    );
    yield r'in_flight_usd';
    yield serializers.serialize(
      object.inFlightUsd,
      specifiedType: const FullType(String),
    );
    yield r'input_tokens';
    yield serializers.serialize(
      object.inputTokens,
      specifiedType: const FullType(int),
    );
    yield r'output_tokens';
    yield serializers.serialize(
      object.outputTokens,
      specifiedType: const FullType(int),
    );
    yield r'role';
    yield serializers.serialize(
      object.role,
      specifiedType: const FullType(String),
    );
    yield r'settled_usd';
    yield serializers.serialize(
      object.settledUsd,
      specifiedType: const FullType(String),
    );
    yield r'unresolved_usd';
    yield serializers.serialize(
      object.unresolvedUsd,
      specifiedType: const FullType(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    RoleUsageView object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required RoleUsageViewBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'calls':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.calls = valueDes;
          break;
        case r'in_flight_usd':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.inFlightUsd = valueDes;
          break;
        case r'input_tokens':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.inputTokens = valueDes;
          break;
        case r'output_tokens':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.outputTokens = valueDes;
          break;
        case r'role':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.role = valueDes;
          break;
        case r'settled_usd':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.settledUsd = valueDes;
          break;
        case r'unresolved_usd':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.unresolvedUsd = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  RoleUsageView deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = RoleUsageViewBuilder();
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


