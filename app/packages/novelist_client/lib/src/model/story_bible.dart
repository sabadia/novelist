//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:novelist_client/src/model/fact_spec.dart';
import 'package:novelist_client/src/model/character_spec.dart';
import 'package:novelist_client/src/model/place_spec.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'story_bible.g.dart';

/// StoryBible
///
/// Properties:
/// * [arcs] 
/// * [characters] 
/// * [facts] 
/// * [locations] 
/// * [premise] 
/// * [styleGuide] 
/// * [worldRules] 
@BuiltValue()
abstract class StoryBible implements Built<StoryBible, StoryBibleBuilder> {
  @BuiltValueField(wireName: r'arcs')
  BuiltList<String> get arcs;

  @BuiltValueField(wireName: r'characters')
  BuiltList<CharacterSpec> get characters;

  @BuiltValueField(wireName: r'facts')
  BuiltList<FactSpec>? get facts;

  @BuiltValueField(wireName: r'locations')
  BuiltList<PlaceSpec> get locations;

  @BuiltValueField(wireName: r'premise')
  String get premise;

  @BuiltValueField(wireName: r'style_guide')
  String get styleGuide;

  @BuiltValueField(wireName: r'world_rules')
  BuiltList<String> get worldRules;

  StoryBible._();

  factory StoryBible([void updates(StoryBibleBuilder b)]) = _$StoryBible;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(StoryBibleBuilder b) => b
      ..facts = ListBuilder();

  @BuiltValueSerializer(custom: true)
  static Serializer<StoryBible> get serializer => _$StoryBibleSerializer();
}

class _$StoryBibleSerializer implements PrimitiveSerializer<StoryBible> {
  @override
  final Iterable<Type> types = const [StoryBible, _$StoryBible];

  @override
  final String wireName = r'StoryBible';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    StoryBible object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'arcs';
    yield serializers.serialize(
      object.arcs,
      specifiedType: const FullType(BuiltList, [FullType(String)]),
    );
    yield r'characters';
    yield serializers.serialize(
      object.characters,
      specifiedType: const FullType(BuiltList, [FullType(CharacterSpec)]),
    );
    if (object.facts != null) {
      yield r'facts';
      yield serializers.serialize(
        object.facts,
        specifiedType: const FullType(BuiltList, [FullType(FactSpec)]),
      );
    }
    yield r'locations';
    yield serializers.serialize(
      object.locations,
      specifiedType: const FullType(BuiltList, [FullType(PlaceSpec)]),
    );
    yield r'premise';
    yield serializers.serialize(
      object.premise,
      specifiedType: const FullType(String),
    );
    yield r'style_guide';
    yield serializers.serialize(
      object.styleGuide,
      specifiedType: const FullType(String),
    );
    yield r'world_rules';
    yield serializers.serialize(
      object.worldRules,
      specifiedType: const FullType(BuiltList, [FullType(String)]),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    StoryBible object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required StoryBibleBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'arcs':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(String)]),
          ) as BuiltList<String>;
          result.arcs.replace(valueDes);
          break;
        case r'characters':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(CharacterSpec)]),
          ) as BuiltList<CharacterSpec>;
          result.characters.replace(valueDes);
          break;
        case r'facts':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(BuiltList, [FullType(FactSpec)]),
          ) as BuiltList<FactSpec>?;
          if (valueDes == null) continue;
          result.facts.replace(valueDes);
          break;
        case r'locations':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(PlaceSpec)]),
          ) as BuiltList<PlaceSpec>;
          result.locations.replace(valueDes);
          break;
        case r'premise':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.premise = valueDes;
          break;
        case r'style_guide':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.styleGuide = valueDes;
          break;
        case r'world_rules':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(String)]),
          ) as BuiltList<String>;
          result.worldRules.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  StoryBible deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = StoryBibleBuilder();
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


