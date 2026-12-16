//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'items.g.dart';

/// Items
///
/// Properties:
/// * [items] 
@BuiltValue()
abstract class Items implements Built<Items, ItemsBuilder> {
  @BuiltValueField(wireName: r'items')
  BuiltList<String> get items;

  Items._();

  factory Items([void updates(ItemsBuilder b)]) = _$Items;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ItemsBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<Items> get serializer => _$ItemsSerializer();
}

class _$ItemsSerializer implements PrimitiveSerializer<Items> {
  @override
  final Iterable<Type> types = const [Items, _$Items];

  @override
  final String wireName = r'Items';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    Items object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'items';
    yield serializers.serialize(
      object.items,
      specifiedType: const FullType(BuiltList, [FullType(String)]),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    Items object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ItemsBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'items':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(String)]),
          ) as BuiltList<String>;
          result.items.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  Items deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ItemsBuilder();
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


