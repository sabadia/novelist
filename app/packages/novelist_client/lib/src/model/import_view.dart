//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:novelist_client/src/model/models_config.dart';
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'import_view.g.dart';

/// ImportView
///
/// Properties:
/// * [connectionsCreated] 
/// * [connectionsReused] 
/// * [keysStored] 
/// * [models] 
/// * [notes] - What could not be brought over, by variable name.
/// * [version] 
@BuiltValue()
abstract class ImportView implements Built<ImportView, ImportViewBuilder> {
  @BuiltValueField(wireName: r'connections_created')
  int get connectionsCreated;

  @BuiltValueField(wireName: r'connections_reused')
  int get connectionsReused;

  @BuiltValueField(wireName: r'keys_stored')
  int get keysStored;

  @BuiltValueField(wireName: r'models')
  ModelsConfig get models;

  /// What could not be brought over, by variable name.
  @BuiltValueField(wireName: r'notes')
  BuiltList<String> get notes;

  @BuiltValueField(wireName: r'version')
  int get version;

  ImportView._();

  factory ImportView([void updates(ImportViewBuilder b)]) = _$ImportView;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ImportViewBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ImportView> get serializer => _$ImportViewSerializer();
}

class _$ImportViewSerializer implements PrimitiveSerializer<ImportView> {
  @override
  final Iterable<Type> types = const [ImportView, _$ImportView];

  @override
  final String wireName = r'ImportView';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ImportView object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'connections_created';
    yield serializers.serialize(
      object.connectionsCreated,
      specifiedType: const FullType(int),
    );
    yield r'connections_reused';
    yield serializers.serialize(
      object.connectionsReused,
      specifiedType: const FullType(int),
    );
    yield r'keys_stored';
    yield serializers.serialize(
      object.keysStored,
      specifiedType: const FullType(int),
    );
    yield r'models';
    yield serializers.serialize(
      object.models,
      specifiedType: const FullType(ModelsConfig),
    );
    yield r'notes';
    yield serializers.serialize(
      object.notes,
      specifiedType: const FullType(BuiltList, [FullType(String)]),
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
    ImportView object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ImportViewBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'connections_created':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.connectionsCreated = valueDes;
          break;
        case r'connections_reused':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.connectionsReused = valueDes;
          break;
        case r'keys_stored':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.keysStored = valueDes;
          break;
        case r'models':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(ModelsConfig),
          ) as ModelsConfig;
          result.models.replace(valueDes);
          break;
        case r'notes':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(String)]),
          ) as BuiltList<String>;
          result.notes.replace(valueDes);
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
  ImportView deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ImportViewBuilder();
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


