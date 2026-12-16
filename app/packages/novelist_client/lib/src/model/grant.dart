//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:novelist_client/src/model/novelist_domain_auth_role.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'grant.g.dart';

/// Grant
///
/// Properties:
/// * [novelId] 
/// * [role] 
@BuiltValue()
abstract class Grant implements Built<Grant, GrantBuilder> {
  @BuiltValueField(wireName: r'novel_id')
  String get novelId;

  @BuiltValueField(wireName: r'role')
  NovelistDomainAuthRole get role;
  // enum roleEnum {  viewer,  editor,  owner,  };

  Grant._();

  factory Grant([void updates(GrantBuilder b)]) = _$Grant;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(GrantBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<Grant> get serializer => _$GrantSerializer();
}

class _$GrantSerializer implements PrimitiveSerializer<Grant> {
  @override
  final Iterable<Type> types = const [Grant, _$Grant];

  @override
  final String wireName = r'Grant';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    Grant object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'novel_id';
    yield serializers.serialize(
      object.novelId,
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
    Grant object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required GrantBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'novel_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.novelId = valueDes;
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
  Grant deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = GrantBuilder();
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


