//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:novelist_client/src/model/models_config.dart';
import 'package:novelist_client/src/model/system_settings.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'validate_body.g.dart';

/// ValidateBody
///
/// Properties:
/// * [models] - Check this instead of the saved configuration.
/// * [system] - Check these limits instead of the saved ones.
@BuiltValue()
abstract class ValidateBody implements Built<ValidateBody, ValidateBodyBuilder> {
  /// Check this instead of the saved configuration.
  @BuiltValueField(wireName: r'models')
  ModelsConfig? get models;

  /// Check these limits instead of the saved ones.
  @BuiltValueField(wireName: r'system')
  SystemSettings? get system;

  ValidateBody._();

  factory ValidateBody([void updates(ValidateBodyBuilder b)]) = _$ValidateBody;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ValidateBodyBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ValidateBody> get serializer => _$ValidateBodySerializer();
}

class _$ValidateBodySerializer implements PrimitiveSerializer<ValidateBody> {
  @override
  final Iterable<Type> types = const [ValidateBody, _$ValidateBody];

  @override
  final String wireName = r'ValidateBody';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ValidateBody object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.models != null) {
      yield r'models';
      yield serializers.serialize(
        object.models,
        specifiedType: const FullType.nullable(ModelsConfig),
      );
    }
    if (object.system != null) {
      yield r'system';
      yield serializers.serialize(
        object.system,
        specifiedType: const FullType.nullable(SystemSettings),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    ValidateBody object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ValidateBodyBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'models':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(ModelsConfig),
          ) as ModelsConfig?;
          if (valueDes == null) continue;
          result.models.replace(valueDes);
          break;
        case r'system':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(SystemSettings),
          ) as SystemSettings?;
          if (valueDes == null) continue;
          result.system.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  ValidateBody deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ValidateBodyBuilder();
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


