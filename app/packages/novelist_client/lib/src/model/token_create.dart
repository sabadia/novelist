//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:novelist_client/src/model/novelist_domain_auth_role.dart';
import 'package:novelist_client/src/model/grant.dart';
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'token_create.g.dart';

/// TokenCreate
///
/// Properties:
/// * [adultContent] - Let this token see and write explicit novels. Without it they are hidden from the token, whatever it was granted.
/// * [agent] - The token is for an outside LLM agent (Claude, Codex, Hermes and others). It can do everything a person can, but cannot start or steer Novelist's own agents. A token made with an agent token is always an agent token.
/// * [expiresInDays] 
/// * [grants] 
/// * [name] 
/// * [role] 
@BuiltValue()
abstract class TokenCreate implements Built<TokenCreate, TokenCreateBuilder> {
  /// Let this token see and write explicit novels. Without it they are hidden from the token, whatever it was granted.
  @BuiltValueField(wireName: r'adult_content')
  bool? get adultContent;

  /// The token is for an outside LLM agent (Claude, Codex, Hermes and others). It can do everything a person can, but cannot start or steer Novelist's own agents. A token made with an agent token is always an agent token.
  @BuiltValueField(wireName: r'agent')
  bool? get agent;

  @BuiltValueField(wireName: r'expires_in_days')
  int? get expiresInDays;

  @BuiltValueField(wireName: r'grants')
  BuiltList<Grant>? get grants;

  @BuiltValueField(wireName: r'name')
  String get name;

  @BuiltValueField(wireName: r'role')
  NovelistDomainAuthRole get role;
  // enum roleEnum {  viewer,  editor,  owner,  };

  TokenCreate._();

  factory TokenCreate([void updates(TokenCreateBuilder b)]) = _$TokenCreate;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(TokenCreateBuilder b) => b
      ..adultContent = false
      ..agent = false;

  @BuiltValueSerializer(custom: true)
  static Serializer<TokenCreate> get serializer => _$TokenCreateSerializer();
}

class _$TokenCreateSerializer implements PrimitiveSerializer<TokenCreate> {
  @override
  final Iterable<Type> types = const [TokenCreate, _$TokenCreate];

  @override
  final String wireName = r'TokenCreate';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    TokenCreate object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.adultContent != null) {
      yield r'adult_content';
      yield serializers.serialize(
        object.adultContent,
        specifiedType: const FullType(bool),
      );
    }
    if (object.agent != null) {
      yield r'agent';
      yield serializers.serialize(
        object.agent,
        specifiedType: const FullType(bool),
      );
    }
    if (object.expiresInDays != null) {
      yield r'expires_in_days';
      yield serializers.serialize(
        object.expiresInDays,
        specifiedType: const FullType.nullable(int),
      );
    }
    if (object.grants != null) {
      yield r'grants';
      yield serializers.serialize(
        object.grants,
        specifiedType: const FullType(BuiltList, [FullType(Grant)]),
      );
    }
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
    TokenCreate object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required TokenCreateBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'adult_content':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(bool),
          ) as bool?;
          if (valueDes == null) continue;
          result.adultContent = valueDes;
          break;
        case r'agent':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(bool),
          ) as bool?;
          if (valueDes == null) continue;
          result.agent = valueDes;
          break;
        case r'expires_in_days':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(int),
          ) as int?;
          if (valueDes == null) continue;
          result.expiresInDays = valueDes;
          break;
        case r'grants':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(BuiltList, [FullType(Grant)]),
          ) as BuiltList<Grant>?;
          if (valueDes == null) continue;
          result.grants.replace(valueDes);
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
  TokenCreate deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = TokenCreateBuilder();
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


