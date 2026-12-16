//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:novelist_client/src/model/export_view.dart';
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'page_export_view.g.dart';

/// PageExportView
///
/// Properties:
/// * [items] 
/// * [nextCursor] 
@BuiltValue()
abstract class PageExportView implements Built<PageExportView, PageExportViewBuilder> {
  @BuiltValueField(wireName: r'items')
  BuiltList<ExportView> get items;

  @BuiltValueField(wireName: r'next_cursor')
  String? get nextCursor;

  PageExportView._();

  factory PageExportView([void updates(PageExportViewBuilder b)]) = _$PageExportView;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(PageExportViewBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<PageExportView> get serializer => _$PageExportViewSerializer();
}

class _$PageExportViewSerializer implements PrimitiveSerializer<PageExportView> {
  @override
  final Iterable<Type> types = const [PageExportView, _$PageExportView];

  @override
  final String wireName = r'PageExportView';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    PageExportView object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'items';
    yield serializers.serialize(
      object.items,
      specifiedType: const FullType(BuiltList, [FullType(ExportView)]),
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
    PageExportView object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required PageExportViewBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'items':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(ExportView)]),
          ) as BuiltList<ExportView>;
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
  PageExportView deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = PageExportViewBuilder();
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


