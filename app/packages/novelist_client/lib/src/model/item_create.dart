//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'item_create.g.dart';

/// ItemCreate
///
/// Properties:
/// * [opensAt] - The scene ordinal it starts holding at.
/// * [text] 
@BuiltValue()
abstract class ItemCreate implements Built<ItemCreate, ItemCreateBuilder> {
  /// The scene ordinal it starts holding at.
  @BuiltValueField(wireName: r'opens_at')
  int? get opensAt;

  @BuiltValueField(wireName: r'text')
  String get text;

  ItemCreate._();

  factory ItemCreate([void updates(ItemCreateBuilder b)]) = _$ItemCreate;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ItemCreateBuilder b) => b
      ..opensAt = 0;

  @BuiltValueSerializer(custom: true)
  static Serializer<ItemCreate> get serializer => _$ItemCreateSerializer();
}

class _$ItemCreateSerializer implements PrimitiveSerializer<ItemCreate> {
  @override
  final Iterable<Type> types = const [ItemCreate, _$ItemCreate];

  @override
  final String wireName = r'ItemCreate';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ItemCreate object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.opensAt != null) {
      yield r'opens_at';
      yield serializers.serialize(
        object.opensAt,
        specifiedType: const FullType(int),
      );
    }
    yield r'text';
    yield serializers.serialize(
      object.text,
      specifiedType: const FullType(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    ItemCreate object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ItemCreateBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'opens_at':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(int),
          ) as int?;
          if (valueDes == null) continue;
          result.opensAt = valueDes;
          break;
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
  ItemCreate deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ItemCreateBuilder();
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


