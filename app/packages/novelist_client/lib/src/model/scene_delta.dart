//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:novelist_client/src/model/disclosure.dart';
import 'package:built_collection/built_collection.dart';
import 'package:novelist_client/src/model/appearance.dart';
import 'package:novelist_client/src/model/use.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'scene_delta.g.dart';

/// What a draft says happened, in the form the validators check.
///
/// Properties:
/// * [appearances] 
/// * [disclosures] 
/// * [flashback] 
/// * [location] 
/// * [ordinal] 
/// * [storyTime] 
/// * [uses] 
@BuiltValue()
abstract class SceneDelta implements Built<SceneDelta, SceneDeltaBuilder> {
  @BuiltValueField(wireName: r'appearances')
  BuiltList<Appearance>? get appearances;

  @BuiltValueField(wireName: r'disclosures')
  BuiltList<Disclosure>? get disclosures;

  @BuiltValueField(wireName: r'flashback')
  bool? get flashback;

  @BuiltValueField(wireName: r'location')
  String? get location;

  @BuiltValueField(wireName: r'ordinal')
  int get ordinal;

  @BuiltValueField(wireName: r'story_time')
  int? get storyTime;

  @BuiltValueField(wireName: r'uses')
  BuiltList<Use>? get uses;

  SceneDelta._();

  factory SceneDelta([void updates(SceneDeltaBuilder b)]) = _$SceneDelta;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(SceneDeltaBuilder b) => b
      ..appearances = ListBuilder()
      ..disclosures = ListBuilder()
      ..flashback = false
      ..uses = ListBuilder();

  @BuiltValueSerializer(custom: true)
  static Serializer<SceneDelta> get serializer => _$SceneDeltaSerializer();
}

class _$SceneDeltaSerializer implements PrimitiveSerializer<SceneDelta> {
  @override
  final Iterable<Type> types = const [SceneDelta, _$SceneDelta];

  @override
  final String wireName = r'SceneDelta';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    SceneDelta object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.appearances != null) {
      yield r'appearances';
      yield serializers.serialize(
        object.appearances,
        specifiedType: const FullType(BuiltList, [FullType(Appearance)]),
      );
    }
    if (object.disclosures != null) {
      yield r'disclosures';
      yield serializers.serialize(
        object.disclosures,
        specifiedType: const FullType(BuiltList, [FullType(Disclosure)]),
      );
    }
    if (object.flashback != null) {
      yield r'flashback';
      yield serializers.serialize(
        object.flashback,
        specifiedType: const FullType(bool),
      );
    }
    if (object.location != null) {
      yield r'location';
      yield serializers.serialize(
        object.location,
        specifiedType: const FullType.nullable(String),
      );
    }
    yield r'ordinal';
    yield serializers.serialize(
      object.ordinal,
      specifiedType: const FullType(int),
    );
    if (object.storyTime != null) {
      yield r'story_time';
      yield serializers.serialize(
        object.storyTime,
        specifiedType: const FullType.nullable(int),
      );
    }
    if (object.uses != null) {
      yield r'uses';
      yield serializers.serialize(
        object.uses,
        specifiedType: const FullType(BuiltList, [FullType(Use)]),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    SceneDelta object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required SceneDeltaBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'appearances':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(BuiltList, [FullType(Appearance)]),
          ) as BuiltList<Appearance>?;
          if (valueDes == null) continue;
          result.appearances.replace(valueDes);
          break;
        case r'disclosures':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(BuiltList, [FullType(Disclosure)]),
          ) as BuiltList<Disclosure>?;
          if (valueDes == null) continue;
          result.disclosures.replace(valueDes);
          break;
        case r'flashback':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(bool),
          ) as bool?;
          if (valueDes == null) continue;
          result.flashback = valueDes;
          break;
        case r'location':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.location = valueDes;
          break;
        case r'ordinal':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.ordinal = valueDes;
          break;
        case r'story_time':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(int),
          ) as int?;
          if (valueDes == null) continue;
          result.storyTime = valueDes;
          break;
        case r'uses':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(BuiltList, [FullType(Use)]),
          ) as BuiltList<Use>?;
          if (valueDes == null) continue;
          result.uses.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  SceneDelta deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = SceneDeltaBuilder();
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


