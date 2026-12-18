//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:novelist_client/src/model/task.dart';
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'repair_brief.g.dart';

/// RepairBrief
///
/// Properties:
/// * [changes] - What changed: what holds now, what no longer does.
/// * [headRevisionId] 
/// * [repair] - The editor's task; answer with the full scene.
/// * [sceneId] 
/// * [stale] - An edit elsewhere left this scene out of step with canon.
@BuiltValue()
abstract class RepairBrief implements Built<RepairBrief, RepairBriefBuilder> {
  /// What changed: what holds now, what no longer does.
  @BuiltValueField(wireName: r'changes')
  BuiltList<String> get changes;

  @BuiltValueField(wireName: r'head_revision_id')
  String? get headRevisionId;

  /// The editor's task; answer with the full scene.
  @BuiltValueField(wireName: r'repair')
  Task? get repair;

  @BuiltValueField(wireName: r'scene_id')
  String get sceneId;

  /// An edit elsewhere left this scene out of step with canon.
  @BuiltValueField(wireName: r'stale')
  bool get stale;

  RepairBrief._();

  factory RepairBrief([void updates(RepairBriefBuilder b)]) = _$RepairBrief;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(RepairBriefBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<RepairBrief> get serializer => _$RepairBriefSerializer();
}

class _$RepairBriefSerializer implements PrimitiveSerializer<RepairBrief> {
  @override
  final Iterable<Type> types = const [RepairBrief, _$RepairBrief];

  @override
  final String wireName = r'RepairBrief';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    RepairBrief object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'changes';
    yield serializers.serialize(
      object.changes,
      specifiedType: const FullType(BuiltList, [FullType(String)]),
    );
    yield r'head_revision_id';
    yield object.headRevisionId == null ? null : serializers.serialize(
      object.headRevisionId,
      specifiedType: const FullType.nullable(String),
    );
    yield r'repair';
    yield object.repair == null ? null : serializers.serialize(
      object.repair,
      specifiedType: const FullType.nullable(Task),
    );
    yield r'scene_id';
    yield serializers.serialize(
      object.sceneId,
      specifiedType: const FullType(String),
    );
    yield r'stale';
    yield serializers.serialize(
      object.stale,
      specifiedType: const FullType(bool),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    RepairBrief object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required RepairBriefBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'changes':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(String)]),
          ) as BuiltList<String>;
          result.changes.replace(valueDes);
          break;
        case r'head_revision_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.headRevisionId = valueDes;
          break;
        case r'repair':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(Task),
          ) as Task?;
          if (valueDes == null) continue;
          result.repair.replace(valueDes);
          break;
        case r'scene_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.sceneId = valueDes;
          break;
        case r'stale':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.stale = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  RepairBrief deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = RepairBriefBuilder();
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


