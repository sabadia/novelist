//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'item_view.g.dart';

/// ItemView
///
/// Properties:
/// * [id] 
/// * [opensAt] 
/// * [position] - Its place in the canon log; the paging cursor.
/// * [resolvedAt] 
/// * [state] 
/// * [text] 
@BuiltValue()
abstract class ItemView implements Built<ItemView, ItemViewBuilder> {
  @BuiltValueField(wireName: r'id')
  String get id;

  @BuiltValueField(wireName: r'opens_at')
  int get opensAt;

  /// Its place in the canon log; the paging cursor.
  @BuiltValueField(wireName: r'position')
  int get position;

  @BuiltValueField(wireName: r'resolved_at')
  int? get resolvedAt;

  @BuiltValueField(wireName: r'state')
  ItemViewStateEnum get state;
  // enum stateEnum {  open,  resolved,  };

  @BuiltValueField(wireName: r'text')
  String get text;

  ItemView._();

  factory ItemView([void updates(ItemViewBuilder b)]) = _$ItemView;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ItemViewBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ItemView> get serializer => _$ItemViewSerializer();
}

class _$ItemViewSerializer implements PrimitiveSerializer<ItemView> {
  @override
  final Iterable<Type> types = const [ItemView, _$ItemView];

  @override
  final String wireName = r'ItemView';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ItemView object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'id';
    yield serializers.serialize(
      object.id,
      specifiedType: const FullType(String),
    );
    yield r'opens_at';
    yield serializers.serialize(
      object.opensAt,
      specifiedType: const FullType(int),
    );
    yield r'position';
    yield serializers.serialize(
      object.position,
      specifiedType: const FullType(int),
    );
    yield r'resolved_at';
    yield object.resolvedAt == null ? null : serializers.serialize(
      object.resolvedAt,
      specifiedType: const FullType.nullable(int),
    );
    yield r'state';
    yield serializers.serialize(
      object.state,
      specifiedType: const FullType(ItemViewStateEnum),
    );
    yield r'text';
    yield serializers.serialize(
      object.text,
      specifiedType: const FullType(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    ItemView object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ItemViewBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.id = valueDes;
          break;
        case r'opens_at':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.opensAt = valueDes;
          break;
        case r'position':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.position = valueDes;
          break;
        case r'resolved_at':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(int),
          ) as int?;
          if (valueDes == null) continue;
          result.resolvedAt = valueDes;
          break;
        case r'state':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(ItemViewStateEnum),
          ) as ItemViewStateEnum;
          result.state = valueDes;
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
  ItemView deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ItemViewBuilder();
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


class ItemViewStateEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'open')
  static const ItemViewStateEnum open = _$itemViewStateEnum_open;
  @BuiltValueEnumConst(wireName: r'resolved')
  static const ItemViewStateEnum resolved = _$itemViewStateEnum_resolved;

  static Serializer<ItemViewStateEnum> get serializer => _$itemViewStateEnumSerializer;

  const ItemViewStateEnum._(String name): super(name);

  static BuiltSet<ItemViewStateEnum> get values => _$itemViewStateEnumValues;
  static ItemViewStateEnum valueOf(String name) => _$itemViewStateEnumValueOf(name);
}

