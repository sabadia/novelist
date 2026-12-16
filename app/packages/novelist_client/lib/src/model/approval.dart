//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'approval.g.dart';

/// Approval
///
/// Properties:
/// * [approved] 
/// * [gate] 
@BuiltValue()
abstract class Approval implements Built<Approval, ApprovalBuilder> {
  @BuiltValueField(wireName: r'approved')
  bool? get approved;

  @BuiltValueField(wireName: r'gate')
  String get gate;

  Approval._();

  factory Approval([void updates(ApprovalBuilder b)]) = _$Approval;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ApprovalBuilder b) => b
      ..approved = true;

  @BuiltValueSerializer(custom: true)
  static Serializer<Approval> get serializer => _$ApprovalSerializer();
}

class _$ApprovalSerializer implements PrimitiveSerializer<Approval> {
  @override
  final Iterable<Type> types = const [Approval, _$Approval];

  @override
  final String wireName = r'Approval';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    Approval object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.approved != null) {
      yield r'approved';
      yield serializers.serialize(
        object.approved,
        specifiedType: const FullType(bool),
      );
    }
    yield r'gate';
    yield serializers.serialize(
      object.gate,
      specifiedType: const FullType(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    Approval object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ApprovalBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'approved':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(bool),
          ) as bool?;
          if (valueDes == null) continue;
          result.approved = valueDes;
          break;
        case r'gate':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.gate = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  Approval deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ApprovalBuilder();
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


