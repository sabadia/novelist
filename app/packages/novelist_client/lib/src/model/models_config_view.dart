//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:novelist_client/src/model/models_config.dart';
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'models_config_view.g.dart';

/// ModelsConfigView
///
/// Properties:
/// * [models] - The saved configuration; null when the source is the file or nothing.
/// * [source_] - Where the worker's models come from now: a saved configuration, the models file, or nowhere.
/// * [version] - The saved configuration's version; 0 when there is none.
@BuiltValue()
abstract class ModelsConfigView implements Built<ModelsConfigView, ModelsConfigViewBuilder> {
  /// The saved configuration; null when the source is the file or nothing.
  @BuiltValueField(wireName: r'models')
  ModelsConfig? get models;

  /// Where the worker's models come from now: a saved configuration, the models file, or nowhere.
  @BuiltValueField(wireName: r'source')
  ModelsConfigViewSource_Enum get source_;
  // enum source_Enum {  database,  file,  none,  };

  /// The saved configuration's version; 0 when there is none.
  @BuiltValueField(wireName: r'version')
  int get version;

  ModelsConfigView._();

  factory ModelsConfigView([void updates(ModelsConfigViewBuilder b)]) = _$ModelsConfigView;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ModelsConfigViewBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ModelsConfigView> get serializer => _$ModelsConfigViewSerializer();
}

class _$ModelsConfigViewSerializer implements PrimitiveSerializer<ModelsConfigView> {
  @override
  final Iterable<Type> types = const [ModelsConfigView, _$ModelsConfigView];

  @override
  final String wireName = r'ModelsConfigView';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ModelsConfigView object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'models';
    yield object.models == null ? null : serializers.serialize(
      object.models,
      specifiedType: const FullType.nullable(ModelsConfig),
    );
    yield r'source';
    yield serializers.serialize(
      object.source_,
      specifiedType: const FullType(ModelsConfigViewSource_Enum),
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
    ModelsConfigView object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ModelsConfigViewBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'models':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(ModelsConfig),
          ) as ModelsConfig?;
          if (valueDes == null) continue;
          result.models.replace(valueDes);
          break;
        case r'source':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(ModelsConfigViewSource_Enum),
          ) as ModelsConfigViewSource_Enum;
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
  ModelsConfigView deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ModelsConfigViewBuilder();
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


/// Where the worker's models come from now: a saved configuration, the models file, or nowhere.
class ModelsConfigViewSource_Enum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'database')
  static const ModelsConfigViewSource_Enum database = _$modelsConfigViewSourceEnum_database;
  @BuiltValueEnumConst(wireName: r'file')
  static const ModelsConfigViewSource_Enum file = _$modelsConfigViewSourceEnum_file;
  @BuiltValueEnumConst(wireName: r'none')
  static const ModelsConfigViewSource_Enum none = _$modelsConfigViewSourceEnum_none;

  static Serializer<ModelsConfigViewSource_Enum> get serializer => _$modelsConfigViewSourceEnumSerializer;

  const ModelsConfigViewSource_Enum._(String name): super(name);

  static BuiltSet<ModelsConfigViewSource_Enum> get values => _$modelsConfigViewSourceEnumValues;
  static ModelsConfigViewSource_Enum valueOf(String name) => _$modelsConfigViewSourceEnumValueOf(name);
}

