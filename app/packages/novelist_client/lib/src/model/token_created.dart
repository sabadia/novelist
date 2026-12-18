//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:novelist_client/src/model/novelist_domain_auth_role.dart';
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'token_created.g.dart';

/// TokenCreated
///
/// Properties:
/// * [adultContent] - The owner allowed this token explicit novels.
/// * [adultContentAt] - When the owner allowed it; null if they have not.
/// * [agent] - The token is for an outside LLM agent.
/// * [createdAt] 
/// * [expiresAt] 
/// * [grants] 
/// * [id] 
/// * [name] 
/// * [revoked] 
/// * [role] 
/// * [token] - The secret. It is shown once and cannot be read again.
@BuiltValue()
abstract class TokenCreated implements Built<TokenCreated, TokenCreatedBuilder> {
  /// The owner allowed this token explicit novels.
  @BuiltValueField(wireName: r'adult_content')
  bool get adultContent;

  /// When the owner allowed it; null if they have not.
  @BuiltValueField(wireName: r'adult_content_at')
  DateTime? get adultContentAt;

  /// The token is for an outside LLM agent.
  @BuiltValueField(wireName: r'agent')
  bool get agent;

  @BuiltValueField(wireName: r'created_at')
  DateTime? get createdAt;

  @BuiltValueField(wireName: r'expires_at')
  DateTime? get expiresAt;

  @BuiltValueField(wireName: r'grants')
  BuiltMap<String, NovelistDomainAuthRole> get grants;

  @BuiltValueField(wireName: r'id')
  String get id;

  @BuiltValueField(wireName: r'name')
  String get name;

  @BuiltValueField(wireName: r'revoked')
  bool get revoked;

  @BuiltValueField(wireName: r'role')
  NovelistDomainAuthRole get role;
  // enum roleEnum {  viewer,  editor,  owner,  };

  /// The secret. It is shown once and cannot be read again.
  @BuiltValueField(wireName: r'token')
  String get token;

  TokenCreated._();

  factory TokenCreated([void updates(TokenCreatedBuilder b)]) = _$TokenCreated;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(TokenCreatedBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<TokenCreated> get serializer => _$TokenCreatedSerializer();
}

class _$TokenCreatedSerializer implements PrimitiveSerializer<TokenCreated> {
  @override
  final Iterable<Type> types = const [TokenCreated, _$TokenCreated];

  @override
  final String wireName = r'TokenCreated';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    TokenCreated object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'adult_content';
    yield serializers.serialize(
      object.adultContent,
      specifiedType: const FullType(bool),
    );
    yield r'adult_content_at';
    yield object.adultContentAt == null ? null : serializers.serialize(
      object.adultContentAt,
      specifiedType: const FullType.nullable(DateTime),
    );
    yield r'agent';
    yield serializers.serialize(
      object.agent,
      specifiedType: const FullType(bool),
    );
    yield r'created_at';
    yield object.createdAt == null ? null : serializers.serialize(
      object.createdAt,
      specifiedType: const FullType.nullable(DateTime),
    );
    yield r'expires_at';
    yield object.expiresAt == null ? null : serializers.serialize(
      object.expiresAt,
      specifiedType: const FullType.nullable(DateTime),
    );
    yield r'grants';
    yield serializers.serialize(
      object.grants,
      specifiedType: const FullType(BuiltMap, [FullType(String), FullType(NovelistDomainAuthRole)]),
    );
    yield r'id';
    yield serializers.serialize(
      object.id,
      specifiedType: const FullType(String),
    );
    yield r'name';
    yield serializers.serialize(
      object.name,
      specifiedType: const FullType(String),
    );
    yield r'revoked';
    yield serializers.serialize(
      object.revoked,
      specifiedType: const FullType(bool),
    );
    yield r'role';
    yield serializers.serialize(
      object.role,
      specifiedType: const FullType(NovelistDomainAuthRole),
    );
    yield r'token';
    yield serializers.serialize(
      object.token,
      specifiedType: const FullType(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    TokenCreated object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required TokenCreatedBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'adult_content':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.adultContent = valueDes;
          break;
        case r'adult_content_at':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(DateTime),
          ) as DateTime?;
          if (valueDes == null) continue;
          result.adultContentAt = valueDes;
          break;
        case r'agent':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.agent = valueDes;
          break;
        case r'created_at':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(DateTime),
          ) as DateTime?;
          if (valueDes == null) continue;
          result.createdAt = valueDes;
          break;
        case r'expires_at':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(DateTime),
          ) as DateTime?;
          if (valueDes == null) continue;
          result.expiresAt = valueDes;
          break;
        case r'grants':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltMap, [FullType(String), FullType(NovelistDomainAuthRole)]),
          ) as BuiltMap<String, NovelistDomainAuthRole>;
          result.grants.replace(valueDes);
          break;
        case r'id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.id = valueDes;
          break;
        case r'name':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.name = valueDes;
          break;
        case r'revoked':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.revoked = valueDes;
          break;
        case r'role':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(NovelistDomainAuthRole),
          ) as NovelistDomainAuthRole;
          result.role = valueDes;
          break;
        case r'token':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.token = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  TokenCreated deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = TokenCreatedBuilder();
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


