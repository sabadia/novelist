//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'prose_write.g.dart';

/// ProseWrite
///
/// Properties:
/// * [text] 
@BuiltValue()
abstract class ProseWrite implements Built<ProseWrite, ProseWriteBuilder> {
  @BuiltValueField(wireName: r'text')
  String get text;

  ProseWrite._();

  factory ProseWrite([void updates(ProseWriteBuilder b)]) = _$ProseWrite;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ProseWriteBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ProseWrite> get serializer => _$ProseWriteSerializer();
}

class _$ProseWriteSerializer implements PrimitiveSerializer<ProseWrite> {
  @override
  final Iterable<Type> types = const [ProseWrite, _$ProseWrite];

  @override
  final String wireName = r'ProseWrite';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ProseWrite object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'text';
    yield serializers.serialize(
      object.text,
      specifiedType: const FullType(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    ProseWrite object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ProseWriteBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'text':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.text = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  ProseWrite deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ProseWriteBuilder();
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


