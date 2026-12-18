//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'appearance.g.dart';

/// A character in the scene. ``present`` means on stage; a mention is only remembered.
///
/// Properties:
/// * [arrives] 
/// * [character] 
/// * [present] 
@BuiltValue()
abstract class Appearance implements Built<Appearance, AppearanceBuilder> {
  @BuiltValueField(wireName: r'arrives')
  bool? get arrives;

  @BuiltValueField(wireName: r'character')
  String get character;

  @BuiltValueField(wireName: r'present')
  bool? get present;

  Appearance._();

  factory Appearance([void updates(AppearanceBuilder b)]) = _$Appearance;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AppearanceBuilder b) => b
      ..arrives = false
      ..present = true;

  @BuiltValueSerializer(custom: true)
  static Serializer<Appearance> get serializer => _$AppearanceSerializer();
}

class _$AppearanceSerializer implements PrimitiveSerializer<Appearance> {
  @override
  final Iterable<Type> types = const [Appearance, _$Appearance];

  @override
  final String wireName = r'Appearance';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    Appearance object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.arrives != null) {
      yield r'arrives';
      yield serializers.serialize(
        object.arrives,
        specifiedType: const FullType(bool),
      );
    }
    yield r'character';
    yield serializers.serialize(
      object.character,
      specifiedType: const FullType(String),
    );
    if (object.present != null) {
      yield r'present';
      yield serializers.serialize(
        object.present,
        specifiedType: const FullType(bool),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    Appearance object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required AppearanceBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'arrives':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(bool),
          ) as bool?;
          if (valueDes == null) continue;
          result.arrives = valueDes;
          break;
        case r'character':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.character = valueDes;
          break;
        case r'present':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(bool),
          ) as bool?;
          if (valueDes == null) continue;
          result.present = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  Appearance deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AppearanceBuilder();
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


