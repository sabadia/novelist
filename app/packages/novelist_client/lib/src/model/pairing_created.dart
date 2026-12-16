//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:novelist_client/src/model/novelist_domain_auth_role.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'pairing_created.g.dart';

/// PairingCreated
///
/// Properties:
/// * [code] - Shown once. Give it to the person, or show it as a QR code; it works once, within ten minutes, and is then swapped for a token.
/// * [expiresAt] 
/// * [name] 
/// * [role] 
@BuiltValue()
abstract class PairingCreated implements Built<PairingCreated, PairingCreatedBuilder> {
  /// Shown once. Give it to the person, or show it as a QR code; it works once, within ten minutes, and is then swapped for a token.
  @BuiltValueField(wireName: r'code')
  String get code;

  @BuiltValueField(wireName: r'expires_at')
  DateTime get expiresAt;

  @BuiltValueField(wireName: r'name')
  String get name;

  @BuiltValueField(wireName: r'role')
  NovelistDomainAuthRole get role;
  // enum roleEnum {  viewer,  editor,  owner,  };

  PairingCreated._();

  factory PairingCreated([void updates(PairingCreatedBuilder b)]) = _$PairingCreated;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(PairingCreatedBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<PairingCreated> get serializer => _$PairingCreatedSerializer();
}

class _$PairingCreatedSerializer implements PrimitiveSerializer<PairingCreated> {
  @override
  final Iterable<Type> types = const [PairingCreated, _$PairingCreated];

  @override
  final String wireName = r'PairingCreated';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    PairingCreated object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'code';
    yield serializers.serialize(
      object.code,
      specifiedType: const FullType(String),
    );
    yield r'expires_at';
    yield serializers.serialize(
      object.expiresAt,
      specifiedType: const FullType(DateTime),
    );
    yield r'name';
    yield serializers.serialize(
      object.name,
      specifiedType: const FullType(String),
    );
    yield r'role';
    yield serializers.serialize(
      object.role,
      specifiedType: const FullType(NovelistDomainAuthRole),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    PairingCreated object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required PairingCreatedBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'code':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.code = valueDes;
          break;
        case r'expires_at':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(DateTime),
          ) as DateTime;
          result.expiresAt = valueDes;
          break;
        case r'name':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.name = valueDes;
          break;
        case r'role':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(NovelistDomainAuthRole),
          ) as NovelistDomainAuthRole;
          result.role = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  PairingCreated deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = PairingCreatedBuilder();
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


