//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'change_view.g.dart';

/// ChangeView
///
/// Properties:
/// * [after] 
/// * [before] 
/// * [op] 
@BuiltValue()
abstract class ChangeView implements Built<ChangeView, ChangeViewBuilder> {
  @BuiltValueField(wireName: r'after')
  BuiltList<String> get after;

  @BuiltValueField(wireName: r'before')
  BuiltList<String> get before;

  @BuiltValueField(wireName: r'op')
  ChangeViewOpEnum get op;
  // enum opEnum {  equal,  insert,  delete,  replace,  };

  ChangeView._();

  factory ChangeView([void updates(ChangeViewBuilder b)]) = _$ChangeView;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ChangeViewBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ChangeView> get serializer => _$ChangeViewSerializer();
}

class _$ChangeViewSerializer implements PrimitiveSerializer<ChangeView> {
  @override
  final Iterable<Type> types = const [ChangeView, _$ChangeView];

  @override
  final String wireName = r'ChangeView';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ChangeView object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'after';
    yield serializers.serialize(
      object.after,
      specifiedType: const FullType(BuiltList, [FullType(String)]),
    );
    yield r'before';
    yield serializers.serialize(
      object.before,
      specifiedType: const FullType(BuiltList, [FullType(String)]),
    );
    yield r'op';
    yield serializers.serialize(
      object.op,
      specifiedType: const FullType(ChangeViewOpEnum),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    ChangeView object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ChangeViewBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'after':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(String)]),
          ) as BuiltList<String>;
          result.after.replace(valueDes);
          break;
        case r'before':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(String)]),
          ) as BuiltList<String>;
          result.before.replace(valueDes);
          break;
        case r'op':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(ChangeViewOpEnum),
          ) as ChangeViewOpEnum;
          result.op = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  ChangeView deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ChangeViewBuilder();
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


class ChangeViewOpEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'equal')
  static const ChangeViewOpEnum equal = _$changeViewOpEnum_equal;
  @BuiltValueEnumConst(wireName: r'insert')
  static const ChangeViewOpEnum insert = _$changeViewOpEnum_insert;
  @BuiltValueEnumConst(wireName: r'delete')
  static const ChangeViewOpEnum delete = _$changeViewOpEnum_delete;
  @BuiltValueEnumConst(wireName: r'replace')
  static const ChangeViewOpEnum replace = _$changeViewOpEnum_replace;

  static Serializer<ChangeViewOpEnum> get serializer => _$changeViewOpEnumSerializer;

  const ChangeViewOpEnum._(String name): super(name);

  static BuiltSet<ChangeViewOpEnum> get values => _$changeViewOpEnumValues;
  static ChangeViewOpEnum valueOf(String name) => _$changeViewOpEnumValueOf(name);
}

