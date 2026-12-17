//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:novelist_client/src/model/provider_view.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'provider_list.g.dart';

/// ProviderList
///
/// Properties:
/// * [items] 
@BuiltValue()
abstract class ProviderList implements Built<ProviderList, ProviderListBuilder> {
  @BuiltValueField(wireName: r'items')
  BuiltList<ProviderView> get items;

  ProviderList._();

  factory ProviderList([void updates(ProviderListBuilder b)]) = _$ProviderList;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ProviderListBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ProviderList> get serializer => _$ProviderListSerializer();
}

class _$ProviderListSerializer implements PrimitiveSerializer<ProviderList> {
  @override
  final Iterable<Type> types = const [ProviderList, _$ProviderList];

  @override
  final String wireName = r'ProviderList';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ProviderList object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'items';
    yield serializers.serialize(
      object.items,
      specifiedType: const FullType(BuiltList, [FullType(ProviderView)]),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    ProviderList object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ProviderListBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'items':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(ProviderView)]),
          ) as BuiltList<ProviderView>;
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
  ProviderList deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ProviderListBuilder();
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


