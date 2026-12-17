//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:novelist_client/src/model/provider_kind.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'provider_create.g.dart';

/// ProviderCreate
///
/// Properties:
/// * [apiKey] - The provider's key. It is never shown again.
/// * [baseUrl] - Where to call it: HTTPS, or HTTP to localhost; no credentials or query. An `openai-compatible` connection needs one; `gemini` has none. The config check reports a connection that does not fit its kind.
/// * [name] - A name for this connection; unique, case aside.
/// * [provider] 
@BuiltValue()
abstract class ProviderCreate implements Built<ProviderCreate, ProviderCreateBuilder> {
  /// The provider's key. It is never shown again.
  @BuiltValueField(wireName: r'api_key')
  String? get apiKey;

  /// Where to call it: HTTPS, or HTTP to localhost; no credentials or query. An `openai-compatible` connection needs one; `gemini` has none. The config check reports a connection that does not fit its kind.
  @BuiltValueField(wireName: r'base_url')
  String? get baseUrl;

  /// A name for this connection; unique, case aside.
  @BuiltValueField(wireName: r'name')
  String get name;

  @BuiltValueField(wireName: r'provider')
  ProviderKind get provider;
  // enum providerEnum {  anthropic,  gemini,  openai-compatible,  ollama,  };

  ProviderCreate._();

  factory ProviderCreate([void updates(ProviderCreateBuilder b)]) = _$ProviderCreate;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ProviderCreateBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ProviderCreate> get serializer => _$ProviderCreateSerializer();
}

class _$ProviderCreateSerializer implements PrimitiveSerializer<ProviderCreate> {
  @override
  final Iterable<Type> types = const [ProviderCreate, _$ProviderCreate];

  @override
  final String wireName = r'ProviderCreate';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ProviderCreate object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.apiKey != null) {
      yield r'api_key';
      yield serializers.serialize(
        object.apiKey,
        specifiedType: const FullType.nullable(String),
      );
    }
    if (object.baseUrl != null) {
      yield r'base_url';
      yield serializers.serialize(
        object.baseUrl,
        specifiedType: const FullType.nullable(String),
      );
    }
    yield r'name';
    yield serializers.serialize(
      object.name,
      specifiedType: const FullType(String),
    );
    yield r'provider';
    yield serializers.serialize(
      object.provider,
      specifiedType: const FullType(ProviderKind),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    ProviderCreate object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ProviderCreateBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'api_key':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.apiKey = valueDes;
          break;
        case r'base_url':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.baseUrl = valueDes;
          break;
        case r'name':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.name = valueDes;
          break;
        case r'provider':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(ProviderKind),
          ) as ProviderKind;
          result.provider = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  ProviderCreate deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ProviderCreateBuilder();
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


