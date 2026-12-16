//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'budget_body.g.dart';

/// BudgetBody
///
/// Properties:
/// * [usd] - The job's cap; null removes it.
@BuiltValue()
abstract class BudgetBody implements Built<BudgetBody, BudgetBodyBuilder> {
  /// The job's cap; null removes it.
  @BuiltValueField(wireName: r'usd')
  String? get usd;

  BudgetBody._();

  factory BudgetBody([void updates(BudgetBodyBuilder b)]) = _$BudgetBody;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(BudgetBodyBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<BudgetBody> get serializer => _$BudgetBodySerializer();
}

class _$BudgetBodySerializer implements PrimitiveSerializer<BudgetBody> {
  @override
  final Iterable<Type> types = const [BudgetBody, _$BudgetBody];

  @override
  final String wireName = r'BudgetBody';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    BudgetBody object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'usd';
    yield object.usd == null ? null : serializers.serialize(
      object.usd,
      specifiedType: const FullType.nullable(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    BudgetBody object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required BudgetBodyBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'usd':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.usd = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  BudgetBody deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = BudgetBodyBuilder();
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


