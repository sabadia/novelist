//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'resolve.g.dart';

/// Resolve
///
/// Properties:
/// * [at] - The scene ordinal it stops holding at (exclusive).
@BuiltValue()
abstract class Resolve implements Built<Resolve, ResolveBuilder> {
  /// The scene ordinal it stops holding at (exclusive).
  @BuiltValueField(wireName: r'at')
  int get at;

  Resolve._();

  factory Resolve([void updates(ResolveBuilder b)]) = _$Resolve;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ResolveBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<Resolve> get serializer => _$ResolveSerializer();
}

class _$ResolveSerializer implements PrimitiveSerializer<Resolve> {
  @override
  final Iterable<Type> types = const [Resolve, _$Resolve];

  @override
  final String wireName = r'Resolve';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    Resolve object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'at';
    yield serializers.serialize(
      object.at,
      specifiedType: const FullType(int),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    Resolve object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ResolveBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'at':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.at = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  Resolve deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ResolveBuilder();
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


