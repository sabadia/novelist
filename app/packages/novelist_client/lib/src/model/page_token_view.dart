//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:novelist_client/src/model/token_view.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'page_token_view.g.dart';

/// PageTokenView
///
/// Properties:
/// * [items] 
/// * [nextCursor] 
@BuiltValue()
abstract class PageTokenView implements Built<PageTokenView, PageTokenViewBuilder> {
  @BuiltValueField(wireName: r'items')
  BuiltList<TokenView> get items;

  @BuiltValueField(wireName: r'next_cursor')
  String? get nextCursor;

  PageTokenView._();

  factory PageTokenView([void updates(PageTokenViewBuilder b)]) = _$PageTokenView;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(PageTokenViewBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<PageTokenView> get serializer => _$PageTokenViewSerializer();
}

class _$PageTokenViewSerializer implements PrimitiveSerializer<PageTokenView> {
  @override
  final Iterable<Type> types = const [PageTokenView, _$PageTokenView];

  @override
  final String wireName = r'PageTokenView';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    PageTokenView object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'items';
    yield serializers.serialize(
      object.items,
      specifiedType: const FullType(BuiltList, [FullType(TokenView)]),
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
    PageTokenView object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required PageTokenViewBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'items':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(TokenView)]),
          ) as BuiltList<TokenView>;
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
  PageTokenView deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = PageTokenViewBuilder();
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


