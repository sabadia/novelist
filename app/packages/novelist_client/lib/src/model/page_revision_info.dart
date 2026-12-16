//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:novelist_client/src/model/revision_info.dart';
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'page_revision_info.g.dart';

/// PageRevisionInfo
///
/// Properties:
/// * [items] 
/// * [nextCursor] 
@BuiltValue()
abstract class PageRevisionInfo implements Built<PageRevisionInfo, PageRevisionInfoBuilder> {
  @BuiltValueField(wireName: r'items')
  BuiltList<RevisionInfo> get items;

  @BuiltValueField(wireName: r'next_cursor')
  String? get nextCursor;

  PageRevisionInfo._();

  factory PageRevisionInfo([void updates(PageRevisionInfoBuilder b)]) = _$PageRevisionInfo;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(PageRevisionInfoBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<PageRevisionInfo> get serializer => _$PageRevisionInfoSerializer();
}

class _$PageRevisionInfoSerializer implements PrimitiveSerializer<PageRevisionInfo> {
  @override
  final Iterable<Type> types = const [PageRevisionInfo, _$PageRevisionInfo];

  @override
  final String wireName = r'PageRevisionInfo';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    PageRevisionInfo object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'items';
    yield serializers.serialize(
      object.items,
      specifiedType: const FullType(BuiltList, [FullType(RevisionInfo)]),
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
    PageRevisionInfo object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required PageRevisionInfoBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'items':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(RevisionInfo)]),
          ) as BuiltList<RevisionInfo>;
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
  PageRevisionInfo deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = PageRevisionInfoBuilder();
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


