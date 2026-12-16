//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'app_compatibility.g.dart';

/// AppCompatibility
///
/// Properties:
/// * [maxVersion] - The newest app known to work, or null when there is no known upper bound.
/// * [minVersion] - The oldest app this server supports.
@BuiltValue()
abstract class AppCompatibility implements Built<AppCompatibility, AppCompatibilityBuilder> {
  /// The newest app known to work, or null when there is no known upper bound.
  @BuiltValueField(wireName: r'max_version')
  String? get maxVersion;

  /// The oldest app this server supports.
  @BuiltValueField(wireName: r'min_version')
  String get minVersion;

  AppCompatibility._();

  factory AppCompatibility([void updates(AppCompatibilityBuilder b)]) = _$AppCompatibility;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AppCompatibilityBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<AppCompatibility> get serializer => _$AppCompatibilitySerializer();
}

class _$AppCompatibilitySerializer implements PrimitiveSerializer<AppCompatibility> {
  @override
  final Iterable<Type> types = const [AppCompatibility, _$AppCompatibility];

  @override
  final String wireName = r'AppCompatibility';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    AppCompatibility object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'max_version';
    yield object.maxVersion == null ? null : serializers.serialize(
      object.maxVersion,
      specifiedType: const FullType.nullable(String),
    );
    yield r'min_version';
    yield serializers.serialize(
      object.minVersion,
      specifiedType: const FullType(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    AppCompatibility object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required AppCompatibilityBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'max_version':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.maxVersion = valueDes;
          break;
        case r'min_version':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.minVersion = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  AppCompatibility deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AppCompatibilityBuilder();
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


