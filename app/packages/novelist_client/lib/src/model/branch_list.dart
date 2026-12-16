//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:novelist_client/src/model/branch_view.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'branch_list.g.dart';

/// BranchList
///
/// Properties:
/// * [items] 
@BuiltValue()
abstract class BranchList implements Built<BranchList, BranchListBuilder> {
  @BuiltValueField(wireName: r'items')
  BuiltList<BranchView> get items;

  BranchList._();

  factory BranchList([void updates(BranchListBuilder b)]) = _$BranchList;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(BranchListBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<BranchList> get serializer => _$BranchListSerializer();
}

class _$BranchListSerializer implements PrimitiveSerializer<BranchList> {
  @override
  final Iterable<Type> types = const [BranchList, _$BranchList];

  @override
  final String wireName = r'BranchList';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    BranchList object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'items';
    yield serializers.serialize(
      object.items,
      specifiedType: const FullType(BuiltList, [FullType(BranchView)]),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    BranchList object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required BranchListBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'items':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(BranchView)]),
          ) as BuiltList<BranchView>;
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
  BranchList deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = BranchListBuilder();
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


