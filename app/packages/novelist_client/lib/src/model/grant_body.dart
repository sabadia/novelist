//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:novelist_client/src/model/novelist_domain_auth_role.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'grant_body.g.dart';

/// GrantBody
///
/// Properties:
/// * [role] 
@BuiltValue()
abstract class GrantBody implements Built<GrantBody, GrantBodyBuilder> {
  @BuiltValueField(wireName: r'role')
  NovelistDomainAuthRole get role;
  // enum roleEnum {  viewer,  editor,  owner,  };

  GrantBody._();

  factory GrantBody([void updates(GrantBodyBuilder b)]) = _$GrantBody;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(GrantBodyBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<GrantBody> get serializer => _$GrantBodySerializer();
}

class _$GrantBodySerializer implements PrimitiveSerializer<GrantBody> {
  @override
  final Iterable<Type> types = const [GrantBody, _$GrantBody];

  @override
  final String wireName = r'GrantBody';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    GrantBody object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'role';
    yield serializers.serialize(
      object.role,
      specifiedType: const FullType(NovelistDomainAuthRole),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    GrantBody object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required GrantBodyBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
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
  GrantBody deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = GrantBodyBuilder();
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


