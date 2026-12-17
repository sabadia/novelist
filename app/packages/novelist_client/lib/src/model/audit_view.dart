//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'audit_view.g.dart';

/// AuditView
///
/// Properties:
/// * [action] 
/// * [at] 
/// * [fields] - Which fields changed. Never their values.
/// * [id] 
/// * [targetId] 
/// * [targetKind] 
/// * [tokenId] 
/// * [tokenName] - The token's name when it made the change.
@BuiltValue()
abstract class AuditView implements Built<AuditView, AuditViewBuilder> {
  @BuiltValueField(wireName: r'action')
  String get action;

  @BuiltValueField(wireName: r'at')
  DateTime? get at;

  /// Which fields changed. Never their values.
  @BuiltValueField(wireName: r'fields')
  BuiltList<String> get fields;

  @BuiltValueField(wireName: r'id')
  String get id;

  @BuiltValueField(wireName: r'target_id')
  String? get targetId;

  @BuiltValueField(wireName: r'target_kind')
  String get targetKind;

  @BuiltValueField(wireName: r'token_id')
  String? get tokenId;

  /// The token's name when it made the change.
  @BuiltValueField(wireName: r'token_name')
  String get tokenName;

  AuditView._();

  factory AuditView([void updates(AuditViewBuilder b)]) = _$AuditView;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AuditViewBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<AuditView> get serializer => _$AuditViewSerializer();
}

class _$AuditViewSerializer implements PrimitiveSerializer<AuditView> {
  @override
  final Iterable<Type> types = const [AuditView, _$AuditView];

  @override
  final String wireName = r'AuditView';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    AuditView object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'action';
    yield serializers.serialize(
      object.action,
      specifiedType: const FullType(String),
    );
    yield r'at';
    yield object.at == null ? null : serializers.serialize(
      object.at,
      specifiedType: const FullType.nullable(DateTime),
    );
    yield r'fields';
    yield serializers.serialize(
      object.fields,
      specifiedType: const FullType(BuiltList, [FullType(String)]),
    );
    yield r'id';
    yield serializers.serialize(
      object.id,
      specifiedType: const FullType(String),
    );
    yield r'target_id';
    yield object.targetId == null ? null : serializers.serialize(
      object.targetId,
      specifiedType: const FullType.nullable(String),
    );
    yield r'target_kind';
    yield serializers.serialize(
      object.targetKind,
      specifiedType: const FullType(String),
    );
    yield r'token_id';
    yield object.tokenId == null ? null : serializers.serialize(
      object.tokenId,
      specifiedType: const FullType.nullable(String),
    );
    yield r'token_name';
    yield serializers.serialize(
      object.tokenName,
      specifiedType: const FullType(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    AuditView object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required AuditViewBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'action':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.action = valueDes;
          break;
        case r'at':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(DateTime),
          ) as DateTime?;
          if (valueDes == null) continue;
          result.at = valueDes;
          break;
        case r'fields':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(String)]),
          ) as BuiltList<String>;
          result.fields.replace(valueDes);
          break;
        case r'id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.id = valueDes;
          break;
        case r'target_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.targetId = valueDes;
          break;
        case r'target_kind':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.targetKind = valueDes;
          break;
        case r'token_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.tokenId = valueDes;
          break;
        case r'token_name':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.tokenName = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  AuditView deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AuditViewBuilder();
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


