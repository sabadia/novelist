//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:novelist_client/src/model/published.dart';
import 'package:novelist_client/src/model/report.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'submitted.g.dart';

/// Submitted
///
/// Properties:
/// * [published] 
/// * [report] 
@BuiltValue()
abstract class Submitted implements Built<Submitted, SubmittedBuilder> {
  @BuiltValueField(wireName: r'published')
  Published get published;

  @BuiltValueField(wireName: r'report')
  Report get report;

  Submitted._();

  factory Submitted([void updates(SubmittedBuilder b)]) = _$Submitted;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(SubmittedBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<Submitted> get serializer => _$SubmittedSerializer();
}

class _$SubmittedSerializer implements PrimitiveSerializer<Submitted> {
  @override
  final Iterable<Type> types = const [Submitted, _$Submitted];

  @override
  final String wireName = r'Submitted';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    Submitted object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'published';
    yield serializers.serialize(
      object.published,
      specifiedType: const FullType(Published),
    );
    yield r'report';
    yield serializers.serialize(
      object.report,
      specifiedType: const FullType(Report),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    Submitted object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required SubmittedBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'published':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(Published),
          ) as Published;
          result.published.replace(valueDes);
          break;
        case r'report':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(Report),
          ) as Report;
          result.report.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  Submitted deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = SubmittedBuilder();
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


