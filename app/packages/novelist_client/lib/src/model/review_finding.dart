//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'review_finding.g.dart';

/// A validator's finding, as an outside agent sends it. Named apart from the app's own.
///
/// Properties:
/// * [contradicts] - false if the evidence is consistent with canon
/// * [evidence] 
/// * [reason] 
/// * [repair] 
@BuiltValue()
abstract class ReviewFinding implements Built<ReviewFinding, ReviewFindingBuilder> {
  /// false if the evidence is consistent with canon
  @BuiltValueField(wireName: r'contradicts')
  bool? get contradicts;

  @BuiltValueField(wireName: r'evidence')
  String get evidence;

  @BuiltValueField(wireName: r'reason')
  String get reason;

  @BuiltValueField(wireName: r'repair')
  String get repair;

  ReviewFinding._();

  factory ReviewFinding([void updates(ReviewFindingBuilder b)]) = _$ReviewFinding;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ReviewFindingBuilder b) => b
      ..contradicts = true;

  @BuiltValueSerializer(custom: true)
  static Serializer<ReviewFinding> get serializer => _$ReviewFindingSerializer();
}

class _$ReviewFindingSerializer implements PrimitiveSerializer<ReviewFinding> {
  @override
  final Iterable<Type> types = const [ReviewFinding, _$ReviewFinding];

  @override
  final String wireName = r'ReviewFinding';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ReviewFinding object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.contradicts != null) {
      yield r'contradicts';
      yield serializers.serialize(
        object.contradicts,
        specifiedType: const FullType(bool),
      );
    }
    yield r'evidence';
    yield serializers.serialize(
      object.evidence,
      specifiedType: const FullType(String),
    );
    yield r'reason';
    yield serializers.serialize(
      object.reason,
      specifiedType: const FullType(String),
    );
    yield r'repair';
    yield serializers.serialize(
      object.repair,
      specifiedType: const FullType(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    ReviewFinding object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ReviewFindingBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'contradicts':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(bool),
          ) as bool?;
          if (valueDes == null) continue;
          result.contradicts = valueDes;
          break;
        case r'evidence':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.evidence = valueDes;
          break;
        case r'reason':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.reason = valueDes;
          break;
        case r'repair':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.repair = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  ReviewFinding deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ReviewFindingBuilder();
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


