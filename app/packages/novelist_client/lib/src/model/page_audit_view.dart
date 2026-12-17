//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:novelist_client/src/model/audit_view.dart';
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'page_audit_view.g.dart';

/// PageAuditView
///
/// Properties:
/// * [items] 
/// * [nextCursor] 
@BuiltValue()
abstract class PageAuditView implements Built<PageAuditView, PageAuditViewBuilder> {
  @BuiltValueField(wireName: r'items')
  BuiltList<AuditView> get items;

  @BuiltValueField(wireName: r'next_cursor')
  String? get nextCursor;

  PageAuditView._();

  factory PageAuditView([void updates(PageAuditViewBuilder b)]) = _$PageAuditView;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(PageAuditViewBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<PageAuditView> get serializer => _$PageAuditViewSerializer();
}

class _$PageAuditViewSerializer implements PrimitiveSerializer<PageAuditView> {
  @override
  final Iterable<Type> types = const [PageAuditView, _$PageAuditView];

  @override
  final String wireName = r'PageAuditView';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    PageAuditView object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'items';
    yield serializers.serialize(
      object.items,
      specifiedType: const FullType(BuiltList, [FullType(AuditView)]),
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
    PageAuditView object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required PageAuditViewBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'items':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(AuditView)]),
          ) as BuiltList<AuditView>;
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
  PageAuditView deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = PageAuditViewBuilder();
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


