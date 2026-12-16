//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:novelist_client/src/model/app_compatibility.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'info.g.dart';

/// Info
///
/// Properties:
/// * [apiVersion] - The URL prefix of the API contract, such as `v1`.
/// * [app] 
/// * [configVersion] - Changes when the server's configuration does.
/// * [features] 
/// * [languages] - Languages a novel can be written in.
/// * [limits] - Maximum lengths and counts the API accepts.
/// * [maxJobUsd] 
/// * [maxNovelUsd] 
/// * [modelsConfigured] - Whether the worker's model file configures any tier; null if this server has no model file to look at (the worker may still have one).
/// * [name] 
/// * [version] - The server's release version.
@BuiltValue()
abstract class Info implements Built<Info, InfoBuilder> {
  /// The URL prefix of the API contract, such as `v1`.
  @BuiltValueField(wireName: r'api_version')
  String get apiVersion;

  @BuiltValueField(wireName: r'app')
  AppCompatibility get app;

  /// Changes when the server's configuration does.
  @BuiltValueField(wireName: r'config_version')
  int get configVersion;

  @BuiltValueField(wireName: r'features')
  BuiltMap<String, bool> get features;

  /// Languages a novel can be written in.
  @BuiltValueField(wireName: r'languages')
  BuiltList<String> get languages;

  /// Maximum lengths and counts the API accepts.
  @BuiltValueField(wireName: r'limits')
  BuiltMap<String, int> get limits;

  @BuiltValueField(wireName: r'max_job_usd')
  int get maxJobUsd;

  @BuiltValueField(wireName: r'max_novel_usd')
  int get maxNovelUsd;

  /// Whether the worker's model file configures any tier; null if this server has no model file to look at (the worker may still have one).
  @BuiltValueField(wireName: r'models_configured')
  bool? get modelsConfigured;

  @BuiltValueField(wireName: r'name')
  String get name;

  /// The server's release version.
  @BuiltValueField(wireName: r'version')
  String get version;

  Info._();

  factory Info([void updates(InfoBuilder b)]) = _$Info;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(InfoBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<Info> get serializer => _$InfoSerializer();
}

class _$InfoSerializer implements PrimitiveSerializer<Info> {
  @override
  final Iterable<Type> types = const [Info, _$Info];

  @override
  final String wireName = r'Info';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    Info object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'api_version';
    yield serializers.serialize(
      object.apiVersion,
      specifiedType: const FullType(String),
    );
    yield r'app';
    yield serializers.serialize(
      object.app,
      specifiedType: const FullType(AppCompatibility),
    );
    yield r'config_version';
    yield serializers.serialize(
      object.configVersion,
      specifiedType: const FullType(int),
    );
    yield r'features';
    yield serializers.serialize(
      object.features,
      specifiedType: const FullType(BuiltMap, [FullType(String), FullType(bool)]),
    );
    yield r'languages';
    yield serializers.serialize(
      object.languages,
      specifiedType: const FullType(BuiltList, [FullType(String)]),
    );
    yield r'limits';
    yield serializers.serialize(
      object.limits,
      specifiedType: const FullType(BuiltMap, [FullType(String), FullType(int)]),
    );
    yield r'max_job_usd';
    yield serializers.serialize(
      object.maxJobUsd,
      specifiedType: const FullType(int),
    );
    yield r'max_novel_usd';
    yield serializers.serialize(
      object.maxNovelUsd,
      specifiedType: const FullType(int),
    );
    yield r'models_configured';
    yield object.modelsConfigured == null ? null : serializers.serialize(
      object.modelsConfigured,
      specifiedType: const FullType.nullable(bool),
    );
    yield r'name';
    yield serializers.serialize(
      object.name,
      specifiedType: const FullType(String),
    );
    yield r'version';
    yield serializers.serialize(
      object.version,
      specifiedType: const FullType(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    Info object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required InfoBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'api_version':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.apiVersion = valueDes;
          break;
        case r'app':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(AppCompatibility),
          ) as AppCompatibility;
          result.app.replace(valueDes);
          break;
        case r'config_version':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.configVersion = valueDes;
          break;
        case r'features':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltMap, [FullType(String), FullType(bool)]),
          ) as BuiltMap<String, bool>;
          result.features.replace(valueDes);
          break;
        case r'languages':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(String)]),
          ) as BuiltList<String>;
          result.languages.replace(valueDes);
          break;
        case r'limits':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltMap, [FullType(String), FullType(int)]),
          ) as BuiltMap<String, int>;
          result.limits.replace(valueDes);
          break;
        case r'max_job_usd':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.maxJobUsd = valueDes;
          break;
        case r'max_novel_usd':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.maxNovelUsd = valueDes;
          break;
        case r'models_configured':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(bool),
          ) as bool?;
          if (valueDes == null) continue;
          result.modelsConfigured = valueDes;
          break;
        case r'name':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.name = valueDes;
          break;
        case r'version':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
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
  Info deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = InfoBuilder();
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


