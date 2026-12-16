//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'revise_request.g.dart';

/// ReviseRequest
///
/// Properties:
/// * [budgetUsd] 
@BuiltValue()
abstract class ReviseRequest implements Built<ReviseRequest, ReviseRequestBuilder> {
  @BuiltValueField(wireName: r'budget_usd')
  String? get budgetUsd;

  ReviseRequest._();

  factory ReviseRequest([void updates(ReviseRequestBuilder b)]) = _$ReviseRequest;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ReviseRequestBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ReviseRequest> get serializer => _$ReviseRequestSerializer();
}

class _$ReviseRequestSerializer implements PrimitiveSerializer<ReviseRequest> {
  @override
  final Iterable<Type> types = const [ReviseRequest, _$ReviseRequest];

  @override
  final String wireName = r'ReviseRequest';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ReviseRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.budgetUsd != null) {
      yield r'budget_usd';
      yield serializers.serialize(
        object.budgetUsd,
        specifiedType: const FullType.nullable(String),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    ReviseRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ReviseRequestBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'budget_usd':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.budgetUsd = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  ReviseRequest deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ReviseRequestBuilder();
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


