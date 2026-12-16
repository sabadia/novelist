//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:novelist_client/src/model/repair_view.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'page_repair_view.g.dart';

/// PageRepairView
///
/// Properties:
/// * [items] 
/// * [nextCursor] 
@BuiltValue()
abstract class PageRepairView implements Built<PageRepairView, PageRepairViewBuilder> {
  @BuiltValueField(wireName: r'items')
  BuiltList<RepairView> get items;

  @BuiltValueField(wireName: r'next_cursor')
  String? get nextCursor;

  PageRepairView._();

  factory PageRepairView([void updates(PageRepairViewBuilder b)]) = _$PageRepairView;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(PageRepairViewBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<PageRepairView> get serializer => _$PageRepairViewSerializer();
}

class _$PageRepairViewSerializer implements PrimitiveSerializer<PageRepairView> {
  @override
  final Iterable<Type> types = const [PageRepairView, _$PageRepairView];

  @override
  final String wireName = r'PageRepairView';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    PageRepairView object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'items';
    yield serializers.serialize(
      object.items,
      specifiedType: const FullType(BuiltList, [FullType(RepairView)]),
    );
    if (object.nextCursor != null) {
      yield r'next_cursor';
      yield serializers.serialize(
        object.nextCursor,
        specifiedType: const FullType.nullable(String),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    PageRepairView object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required PageRepairViewBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'items':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(RepairView)]),
          ) as BuiltList<RepairView>;
          result.items.replace(valueDes);
          break;
        case r'next_cursor':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.nextCursor = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  PageRepairView deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = PageRepairViewBuilder();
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


