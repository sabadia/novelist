//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'pairing_redeem.g.dart';

/// PairingRedeem
///
/// Properties:
/// * [code] - The code, with or without the dash.
@BuiltValue()
abstract class PairingRedeem implements Built<PairingRedeem, PairingRedeemBuilder> {
  /// The code, with or without the dash.
  @BuiltValueField(wireName: r'code')
  String get code;

  PairingRedeem._();

  factory PairingRedeem([void updates(PairingRedeemBuilder b)]) = _$PairingRedeem;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(PairingRedeemBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<PairingRedeem> get serializer => _$PairingRedeemSerializer();
}

class _$PairingRedeemSerializer implements PrimitiveSerializer<PairingRedeem> {
  @override
  final Iterable<Type> types = const [PairingRedeem, _$PairingRedeem];

  @override
  final String wireName = r'PairingRedeem';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    PairingRedeem object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'code';
    yield serializers.serialize(
      object.code,
      specifiedType: const FullType(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    PairingRedeem object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required PairingRedeemBuilder result,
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
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  PairingRedeem deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = PairingRedeemBuilder();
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


