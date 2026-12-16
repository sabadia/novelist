//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:novelist_client/src/model/tier.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'novel_settings.g.dart';

/// NovelSettings
///
/// Properties:
/// * [roleTiers] - Roles that should use a tier other than their default.
/// * [usdBudget] - Cap on all spend on this novel; null for none.
@BuiltValue()
abstract class NovelSettings implements Built<NovelSettings, NovelSettingsBuilder> {
  /// Roles that should use a tier other than their default.
  @BuiltValueField(wireName: r'role_tiers')
  BuiltMap<String, Tier>? get roleTiers;

  /// Cap on all spend on this novel; null for none.
  @BuiltValueField(wireName: r'usd_budget')
  String? get usdBudget;

  NovelSettings._();

  factory NovelSettings([void updates(NovelSettingsBuilder b)]) = _$NovelSettings;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(NovelSettingsBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<NovelSettings> get serializer => _$NovelSettingsSerializer();
}

class _$NovelSettingsSerializer implements PrimitiveSerializer<NovelSettings> {
  @override
  final Iterable<Type> types = const [NovelSettings, _$NovelSettings];

  @override
  final String wireName = r'NovelSettings';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    NovelSettings object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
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
  }

  @override
  Object serialize(
    Serializers serializers,
    NovelSettings object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required NovelSettingsBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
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
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  NovelSettings deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = NovelSettingsBuilder();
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


