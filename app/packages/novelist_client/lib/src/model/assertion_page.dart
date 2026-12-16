//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:novelist_client/src/model/assertion_view.dart';
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'assertion_page.g.dart';

/// AssertionPage
///
/// Properties:
/// * [items] 
/// * [nextAfter] - Send as `after` for the next page; null at the end.
@BuiltValue()
abstract class AssertionPage implements Built<AssertionPage, AssertionPageBuilder> {
  @BuiltValueField(wireName: r'items')
  BuiltList<AssertionView> get items;

  /// Send as `after` for the next page; null at the end.
  @BuiltValueField(wireName: r'next_after')
  int? get nextAfter;

  AssertionPage._();

  factory AssertionPage([void updates(AssertionPageBuilder b)]) = _$AssertionPage;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AssertionPageBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<AssertionPage> get serializer => _$AssertionPageSerializer();
}

class _$AssertionPageSerializer implements PrimitiveSerializer<AssertionPage> {
  @override
  final Iterable<Type> types = const [AssertionPage, _$AssertionPage];

  @override
  final String wireName = r'AssertionPage';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    AssertionPage object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'items';
    yield serializers.serialize(
      object.items,
      specifiedType: const FullType(BuiltList, [FullType(AssertionView)]),
    );
    yield r'next_after';
    yield object.nextAfter == null ? null : serializers.serialize(
      object.nextAfter,
      specifiedType: const FullType.nullable(int),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    AssertionPage object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required AssertionPageBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'items':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(AssertionView)]),
          ) as BuiltList<AssertionView>;
          result.items.replace(valueDes);
          break;
        case r'next_after':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(int),
          ) as int?;
          if (valueDes == null) continue;
          result.nextAfter = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  AssertionPage deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AssertionPageBuilder();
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


