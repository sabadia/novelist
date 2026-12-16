//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:novelist_client/src/model/novel_view.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'page_novel_view.g.dart';

/// PageNovelView
///
/// Properties:
/// * [items] 
/// * [nextCursor] 
@BuiltValue()
abstract class PageNovelView implements Built<PageNovelView, PageNovelViewBuilder> {
  @BuiltValueField(wireName: r'items')
  BuiltList<NovelView> get items;

  @BuiltValueField(wireName: r'next_cursor')
  String? get nextCursor;

  PageNovelView._();

  factory PageNovelView([void updates(PageNovelViewBuilder b)]) = _$PageNovelView;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(PageNovelViewBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<PageNovelView> get serializer => _$PageNovelViewSerializer();
}

class _$PageNovelViewSerializer implements PrimitiveSerializer<PageNovelView> {
  @override
  final Iterable<Type> types = const [PageNovelView, _$PageNovelView];

  @override
  final String wireName = r'PageNovelView';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    PageNovelView object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'items';
    yield serializers.serialize(
      object.items,
      specifiedType: const FullType(BuiltList, [FullType(NovelView)]),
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
    PageNovelView object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required PageNovelViewBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'items':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(NovelView)]),
          ) as BuiltList<NovelView>;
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
  PageNovelView deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = PageNovelViewBuilder();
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


