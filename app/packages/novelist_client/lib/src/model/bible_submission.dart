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

part 'bible_submission.g.dart';

/// The architect's answer, as the API takes it (text with a NUL character is refused).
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
abstract class BibleSubmission implements Built<BibleSubmission, BibleSubmissionBuilder> {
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

  BibleSubmission._();

  factory BibleSubmission([void updates(BibleSubmissionBuilder b)]) = _$BibleSubmission;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(BibleSubmissionBuilder b) => b
      ..facts = ListBuilder();

  @BuiltValueSerializer(custom: true)
  static Serializer<BibleSubmission> get serializer => _$BibleSubmissionSerializer();
}

class _$BibleSubmissionSerializer implements PrimitiveSerializer<BibleSubmission> {
  @override
  final Iterable<Type> types = const [BibleSubmission, _$BibleSubmission];

  @override
  final String wireName = r'BibleSubmission';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    BibleSubmission object, {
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
    BibleSubmission object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required BibleSubmissionBuilder result,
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
  BibleSubmission deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = BibleSubmissionBuilder();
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


