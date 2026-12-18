//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:novelist_client/src/model/task.dart';
import 'package:built_collection/built_collection.dart';
import 'package:novelist_client/src/model/manifest.dart';
import 'package:novelist_client/src/model/entity_ref.dart';
import 'package:built_value/json_object.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'draft_packet.g.dart';

/// DraftPacket
///
/// Properties:
/// * [addendum] 
/// * [contextBody] 
/// * [contextPrefix] - The novel's stable foundation.
/// * [draft] - The novelist's task. Answer with the scene's prose.
/// * [entities] 
/// * [heat] 
/// * [manifest] 
/// * [onStage] - Entity ids of the characters on stage.
/// * [plan] 
/// * [words] 
@BuiltValue()
abstract class DraftPacket implements Built<DraftPacket, DraftPacketBuilder> {
  @BuiltValueField(wireName: r'addendum')
  String get addendum;

  @BuiltValueField(wireName: r'context_body')
  String get contextBody;

  /// The novel's stable foundation.
  @BuiltValueField(wireName: r'context_prefix')
  String get contextPrefix;

  /// The novelist's task. Answer with the scene's prose.
  @BuiltValueField(wireName: r'draft')
  Task get draft;

  @BuiltValueField(wireName: r'entities')
  BuiltList<EntityRef> get entities;

  @BuiltValueField(wireName: r'heat')
  int? get heat;

  @BuiltValueField(wireName: r'manifest')
  Manifest get manifest;

  /// Entity ids of the characters on stage.
  @BuiltValueField(wireName: r'on_stage')
  BuiltList<String> get onStage;

  @BuiltValueField(wireName: r'plan')
  String get plan;

  @BuiltValueField(wireName: r'words')
  BuiltList<JsonObject?> get words;

  DraftPacket._();

  factory DraftPacket([void updates(DraftPacketBuilder b)]) = _$DraftPacket;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(DraftPacketBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<DraftPacket> get serializer => _$DraftPacketSerializer();
}

class _$DraftPacketSerializer implements PrimitiveSerializer<DraftPacket> {
  @override
  final Iterable<Type> types = const [DraftPacket, _$DraftPacket];

  @override
  final String wireName = r'DraftPacket';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    DraftPacket object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'addendum';
    yield serializers.serialize(
      object.addendum,
      specifiedType: const FullType(String),
    );
    yield r'context_body';
    yield serializers.serialize(
      object.contextBody,
      specifiedType: const FullType(String),
    );
    yield r'context_prefix';
    yield serializers.serialize(
      object.contextPrefix,
      specifiedType: const FullType(String),
    );
    yield r'draft';
    yield serializers.serialize(
      object.draft,
      specifiedType: const FullType(Task),
    );
    yield r'entities';
    yield serializers.serialize(
      object.entities,
      specifiedType: const FullType(BuiltList, [FullType(EntityRef)]),
    );
    yield r'heat';
    yield object.heat == null ? null : serializers.serialize(
      object.heat,
      specifiedType: const FullType.nullable(int),
    );
    yield r'manifest';
    yield serializers.serialize(
      object.manifest,
      specifiedType: const FullType(Manifest),
    );
    yield r'on_stage';
    yield serializers.serialize(
      object.onStage,
      specifiedType: const FullType(BuiltList, [FullType(String)]),
    );
    yield r'plan';
    yield serializers.serialize(
      object.plan,
      specifiedType: const FullType(String),
    );
    yield r'words';
    yield serializers.serialize(
      object.words,
      specifiedType: const FullType(BuiltList, [FullType.nullable(JsonObject)]),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    DraftPacket object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required DraftPacketBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'addendum':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.addendum = valueDes;
          break;
        case r'context_body':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.contextBody = valueDes;
          break;
        case r'context_prefix':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.contextPrefix = valueDes;
          break;
        case r'draft':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(Task),
          ) as Task;
          result.draft.replace(valueDes);
          break;
        case r'entities':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(EntityRef)]),
          ) as BuiltList<EntityRef>;
          result.entities.replace(valueDes);
          break;
        case r'heat':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(int),
          ) as int?;
          if (valueDes == null) continue;
          result.heat = valueDes;
          break;
        case r'manifest':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(Manifest),
          ) as Manifest;
          result.manifest.replace(valueDes);
          break;
        case r'on_stage':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(String)]),
          ) as BuiltList<String>;
          result.onStage.replace(valueDes);
          break;
        case r'plan':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.plan = valueDes;
          break;
        case r'words':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType.nullable(JsonObject)]),
          ) as BuiltList<JsonObject?>;
          result.words.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  DraftPacket deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = DraftPacketBuilder();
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


