//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'system_settings.g.dart';

/// Limits the API process applies to every caller.
///
/// Properties:
/// * [authFailuresPerMinute] - Failed sign-ins one address may make per minute before it is refused for the rest of the minute; 0 turns it off.
/// * [rateLimitPerMinute] - Requests one caller may make per minute; 0 turns the limit off.
@BuiltValue()
abstract class SystemSettings implements Built<SystemSettings, SystemSettingsBuilder> {
  /// Failed sign-ins one address may make per minute before it is refused for the rest of the minute; 0 turns it off.
  @BuiltValueField(wireName: r'auth_failures_per_minute')
  int? get authFailuresPerMinute;

  /// Requests one caller may make per minute; 0 turns the limit off.
  @BuiltValueField(wireName: r'rate_limit_per_minute')
  int? get rateLimitPerMinute;

  SystemSettings._();

  factory SystemSettings([void updates(SystemSettingsBuilder b)]) = _$SystemSettings;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(SystemSettingsBuilder b) => b
      ..authFailuresPerMinute = 30
      ..rateLimitPerMinute = 600;

  @BuiltValueSerializer(custom: true)
  static Serializer<SystemSettings> get serializer => _$SystemSettingsSerializer();
}

class _$SystemSettingsSerializer implements PrimitiveSerializer<SystemSettings> {
  @override
  final Iterable<Type> types = const [SystemSettings, _$SystemSettings];

  @override
  final String wireName = r'SystemSettings';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    SystemSettings object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.authFailuresPerMinute != null) {
      yield r'auth_failures_per_minute';
      yield serializers.serialize(
        object.authFailuresPerMinute,
        specifiedType: const FullType(int),
      );
    }
    if (object.rateLimitPerMinute != null) {
      yield r'rate_limit_per_minute';
      yield serializers.serialize(
        object.rateLimitPerMinute,
        specifiedType: const FullType(int),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    SystemSettings object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required SystemSettingsBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'auth_failures_per_minute':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(int),
          ) as int?;
          if (valueDes == null) continue;
          result.authFailuresPerMinute = valueDes;
          break;
        case r'rate_limit_per_minute':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(int),
          ) as int?;
          if (valueDes == null) continue;
          result.rateLimitPerMinute = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  SystemSettings deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = SystemSettingsBuilder();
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


