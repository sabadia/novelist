//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:novelist_client/src/model/provider_kind.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'provider_view.g.dart';

/// ProviderView
///
/// Properties:
/// * [baseUrl] 
/// * [createdAt] 
/// * [hasKey] - A key is stored. The key itself can never be read back.
/// * [id] 
/// * [keyLast4] - The last four characters, to tell two keys apart; null for a short key.
/// * [keyReadable] - Whether the stored key can be opened with the server's secret key; null when there is no key. False means the secret key changed: enter the key again.
/// * [name] 
/// * [provider] 
/// * [updatedAt] 
/// * [version] 
@BuiltValue()
abstract class ProviderView implements Built<ProviderView, ProviderViewBuilder> {
  @BuiltValueField(wireName: r'base_url')
  String? get baseUrl;

  @BuiltValueField(wireName: r'created_at')
  DateTime? get createdAt;

  /// A key is stored. The key itself can never be read back.
  @BuiltValueField(wireName: r'has_key')
  bool get hasKey;

  @BuiltValueField(wireName: r'id')
  String get id;

  /// The last four characters, to tell two keys apart; null for a short key.
  @BuiltValueField(wireName: r'key_last4')
  String? get keyLast4;

  /// Whether the stored key can be opened with the server's secret key; null when there is no key. False means the secret key changed: enter the key again.
  @BuiltValueField(wireName: r'key_readable')
  bool? get keyReadable;

  @BuiltValueField(wireName: r'name')
  String get name;

  @BuiltValueField(wireName: r'provider')
  ProviderKind get provider;
  // enum providerEnum {  anthropic,  gemini,  openai-compatible,  ollama,  };

  @BuiltValueField(wireName: r'updated_at')
  DateTime? get updatedAt;

  @BuiltValueField(wireName: r'version')
  int get version;

  ProviderView._();

  factory ProviderView([void updates(ProviderViewBuilder b)]) = _$ProviderView;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ProviderViewBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ProviderView> get serializer => _$ProviderViewSerializer();
}

class _$ProviderViewSerializer implements PrimitiveSerializer<ProviderView> {
  @override
  final Iterable<Type> types = const [ProviderView, _$ProviderView];

  @override
  final String wireName = r'ProviderView';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ProviderView object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'base_url';
    yield object.baseUrl == null ? null : serializers.serialize(
      object.baseUrl,
      specifiedType: const FullType.nullable(String),
    );
    yield r'created_at';
    yield object.createdAt == null ? null : serializers.serialize(
      object.createdAt,
      specifiedType: const FullType.nullable(DateTime),
    );
    yield r'has_key';
    yield serializers.serialize(
      object.hasKey,
      specifiedType: const FullType(bool),
    );
    yield r'id';
    yield serializers.serialize(
      object.id,
      specifiedType: const FullType(String),
    );
    yield r'key_last4';
    yield object.keyLast4 == null ? null : serializers.serialize(
      object.keyLast4,
      specifiedType: const FullType.nullable(String),
    );
    yield r'key_readable';
    yield object.keyReadable == null ? null : serializers.serialize(
      object.keyReadable,
      specifiedType: const FullType.nullable(bool),
    );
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
    yield r'updated_at';
    yield object.updatedAt == null ? null : serializers.serialize(
      object.updatedAt,
      specifiedType: const FullType.nullable(DateTime),
    );
    yield r'version';
    yield serializers.serialize(
      object.version,
      specifiedType: const FullType(int),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    ProviderView object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ProviderViewBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'base_url':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.baseUrl = valueDes;
          break;
        case r'created_at':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(DateTime),
          ) as DateTime?;
          if (valueDes == null) continue;
          result.createdAt = valueDes;
          break;
        case r'has_key':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.hasKey = valueDes;
          break;
        case r'id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.id = valueDes;
          break;
        case r'key_last4':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.keyLast4 = valueDes;
          break;
        case r'key_readable':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(bool),
          ) as bool?;
          if (valueDes == null) continue;
          result.keyReadable = valueDes;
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
        case r'updated_at':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(DateTime),
          ) as DateTime?;
          if (valueDes == null) continue;
          result.updatedAt = valueDes;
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
  ProviderView deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ProviderViewBuilder();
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


