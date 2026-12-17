//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:novelist_client/src/model/system_settings.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'system_view.g.dart';

/// SystemView
///
/// Properties:
/// * [settings] 
/// * [source_] 
/// * [version] - The saved version; 0 while the defaults are in force.
@BuiltValue()
abstract class SystemView implements Built<SystemView, SystemViewBuilder> {
  @BuiltValueField(wireName: r'settings')
  SystemSettings get settings;

  @BuiltValueField(wireName: r'source')
  SystemViewSource_Enum get source_;
  // enum source_Enum {  database,  default,  };

  /// The saved version; 0 while the defaults are in force.
  @BuiltValueField(wireName: r'version')
  int get version;

  SystemView._();

  factory SystemView([void updates(SystemViewBuilder b)]) = _$SystemView;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(SystemViewBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<SystemView> get serializer => _$SystemViewSerializer();
}

class _$SystemViewSerializer implements PrimitiveSerializer<SystemView> {
  @override
  final Iterable<Type> types = const [SystemView, _$SystemView];

  @override
  final String wireName = r'SystemView';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    SystemView object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'settings';
    yield serializers.serialize(
      object.settings,
      specifiedType: const FullType(SystemSettings),
    );
    yield r'source';
    yield serializers.serialize(
      object.source_,
      specifiedType: const FullType(SystemViewSource_Enum),
    );
    yield r'version';
    yield serializers.serialize(
      object.version,
      specifiedType: const FullType(int),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    SystemView object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required SystemViewBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'settings':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(SystemSettings),
          ) as SystemSettings;
          result.settings.replace(valueDes);
          break;
        case r'source':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(SystemViewSource_Enum),
          ) as SystemViewSource_Enum;
          result.source_ = valueDes;
          break;
        case r'version':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.version = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  SystemView deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = SystemViewBuilder();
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


class SystemViewSource_Enum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'database')
  static const SystemViewSource_Enum database = _$systemViewSourceEnum_database;
  @BuiltValueEnumConst(wireName: r'default')
  static const SystemViewSource_Enum default_ = _$systemViewSourceEnum_default_;

  static Serializer<SystemViewSource_Enum> get serializer => _$systemViewSourceEnumSerializer;

  const SystemViewSource_Enum._(String name): super(name);

  static BuiltSet<SystemViewSource_Enum> get values => _$systemViewSourceEnumValues;
  static SystemViewSource_Enum valueOf(String name) => _$systemViewSourceEnumValueOf(name);
}

