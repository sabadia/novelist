//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:novelist_client/src/model/tier.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'settings_view.g.dart';

/// SettingsView
///
/// Properties:
/// * [configuredTiers] - Tiers the worker can run; null if this server does not know.
/// * [defaults] - The tier each role uses unless overridden.
/// * [roleTiers] - Roles that should use a tier other than their default.
/// * [usdBudget] - Cap on all spend on this novel; null for none.
/// * [version] 
@BuiltValue()
abstract class SettingsView implements Built<SettingsView, SettingsViewBuilder> {
  /// Tiers the worker can run; null if this server does not know.
  @BuiltValueField(wireName: r'configured_tiers')
  BuiltList<Tier>? get configuredTiers;

  /// The tier each role uses unless overridden.
  @BuiltValueField(wireName: r'defaults')
  BuiltMap<String, Tier> get defaults;

  /// Roles that should use a tier other than their default.
  @BuiltValueField(wireName: r'role_tiers')
  BuiltMap<String, Tier>? get roleTiers;

  /// Cap on all spend on this novel; null for none.
  @BuiltValueField(wireName: r'usd_budget')
  String? get usdBudget;

  @BuiltValueField(wireName: r'version')
  int get version;

  SettingsView._();

  factory SettingsView([void updates(SettingsViewBuilder b)]) = _$SettingsView;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(SettingsViewBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<SettingsView> get serializer => _$SettingsViewSerializer();
}

class _$SettingsViewSerializer implements PrimitiveSerializer<SettingsView> {
  @override
  final Iterable<Type> types = const [SettingsView, _$SettingsView];

  @override
  final String wireName = r'SettingsView';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    SettingsView object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'configured_tiers';
    yield object.configuredTiers == null ? null : serializers.serialize(
      object.configuredTiers,
      specifiedType: const FullType.nullable(BuiltList, [FullType(Tier)]),
    );
    yield r'defaults';
    yield serializers.serialize(
      object.defaults,
      specifiedType: const FullType(BuiltMap, [FullType(String), FullType(Tier)]),
    );
    if (object.roleTiers != null) {
      yield r'role_tiers';
      yield serializers.serialize(
        object.roleTiers,
        specifiedType: const FullType(BuiltMap, [FullType(String), FullType(Tier)]),
      );
    }
    if (object.usdBudget != null) {
      yield r'usd_budget';
      yield serializers.serialize(
        object.usdBudget,
        specifiedType: const FullType.nullable(String),
      );
    }
    yield r'version';
    yield serializers.serialize(
      object.version,
      specifiedType: const FullType(int),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    SettingsView object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required SettingsViewBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'configured_tiers':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(BuiltList, [FullType(Tier)]),
          ) as BuiltList<Tier>?;
          if (valueDes == null) continue;
          result.configuredTiers.replace(valueDes);
          break;
        case r'defaults':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltMap, [FullType(String), FullType(Tier)]),
          ) as BuiltMap<String, Tier>;
          result.defaults.replace(valueDes);
          break;
        case r'role_tiers':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(BuiltMap, [FullType(String), FullType(Tier)]),
          ) as BuiltMap<String, Tier>?;
          if (valueDes == null) continue;
          result.roleTiers.replace(valueDes);
          break;
        case r'usd_budget':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.usdBudget = valueDes;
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
  SettingsView deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = SettingsViewBuilder();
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


