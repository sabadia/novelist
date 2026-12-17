//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'secret_store_view.g.dart';

/// SecretStoreView
///
/// Properties:
/// * [configured] - The server has a secret key, so keys can be stored.
/// * [storedKeys] 
/// * [unreadableKeys] - Stored keys that cannot be opened with the current secret key.
@BuiltValue()
abstract class SecretStoreView implements Built<SecretStoreView, SecretStoreViewBuilder> {
  /// The server has a secret key, so keys can be stored.
  @BuiltValueField(wireName: r'configured')
  bool get configured;

  @BuiltValueField(wireName: r'stored_keys')
  int get storedKeys;

  /// Stored keys that cannot be opened with the current secret key.
  @BuiltValueField(wireName: r'unreadable_keys')
  int get unreadableKeys;

  SecretStoreView._();

  factory SecretStoreView([void updates(SecretStoreViewBuilder b)]) = _$SecretStoreView;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(SecretStoreViewBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<SecretStoreView> get serializer => _$SecretStoreViewSerializer();
}

class _$SecretStoreViewSerializer implements PrimitiveSerializer<SecretStoreView> {
  @override
  final Iterable<Type> types = const [SecretStoreView, _$SecretStoreView];

  @override
  final String wireName = r'SecretStoreView';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    SecretStoreView object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'configured';
    yield serializers.serialize(
      object.configured,
      specifiedType: const FullType(bool),
    );
    yield r'stored_keys';
    yield serializers.serialize(
      object.storedKeys,
      specifiedType: const FullType(int),
    );
    yield r'unreadable_keys';
    yield serializers.serialize(
      object.unreadableKeys,
      specifiedType: const FullType(int),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    SecretStoreView object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required SecretStoreViewBuilder result,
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
        case r'stored_keys':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.storedKeys = valueDes;
          break;
        case r'unreadable_keys':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.unreadableKeys = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  SecretStoreView deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = SecretStoreViewBuilder();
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


