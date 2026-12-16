//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:novelist_client/src/model/change_view.dart';
import 'package:built_collection/built_collection.dart';
import 'package:novelist_client/src/model/repair_status.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'repair_detail.g.dart';

/// RepairDetail
///
/// Properties:
/// * [baseRevisionId] - The revision this repair was written against.
/// * [changes] - By paragraph, against the current text.
/// * [createdAt] 
/// * [decidedAt] 
/// * [id] 
/// * [publishedRevisionId] - Set once it was approved.
/// * [sceneId] 
/// * [sceneOrdinal] 
/// * [status] 
/// * [text] - The proposed prose.
/// * [unresolved] - Problems the validators still saw in the proposed text.
/// * [words] 
/// * [wordsAdded] 
/// * [wordsRemoved] 
@BuiltValue()
abstract class RepairDetail implements Built<RepairDetail, RepairDetailBuilder> {
  /// The revision this repair was written against.
  @BuiltValueField(wireName: r'base_revision_id')
  String get baseRevisionId;

  /// By paragraph, against the current text.
  @BuiltValueField(wireName: r'changes')
  BuiltList<ChangeView> get changes;

  @BuiltValueField(wireName: r'created_at')
  DateTime? get createdAt;

  @BuiltValueField(wireName: r'decided_at')
  DateTime? get decidedAt;

  @BuiltValueField(wireName: r'id')
  String get id;

  /// Set once it was approved.
  @BuiltValueField(wireName: r'published_revision_id')
  String? get publishedRevisionId;

  @BuiltValueField(wireName: r'scene_id')
  String get sceneId;

  @BuiltValueField(wireName: r'scene_ordinal')
  int get sceneOrdinal;

  @BuiltValueField(wireName: r'status')
  RepairStatus get status;
  // enum statusEnum {  proposed,  approved,  rejected,  superseded,  };

  /// The proposed prose.
  @BuiltValueField(wireName: r'text')
  String get text;

  /// Problems the validators still saw in the proposed text.
  @BuiltValueField(wireName: r'unresolved')
  int get unresolved;

  @BuiltValueField(wireName: r'words')
  int get words;

  @BuiltValueField(wireName: r'words_added')
  int get wordsAdded;

  @BuiltValueField(wireName: r'words_removed')
  int get wordsRemoved;

  RepairDetail._();

  factory RepairDetail([void updates(RepairDetailBuilder b)]) = _$RepairDetail;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(RepairDetailBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<RepairDetail> get serializer => _$RepairDetailSerializer();
}

class _$RepairDetailSerializer implements PrimitiveSerializer<RepairDetail> {
  @override
  final Iterable<Type> types = const [RepairDetail, _$RepairDetail];

  @override
  final String wireName = r'RepairDetail';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    RepairDetail object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'base_revision_id';
    yield serializers.serialize(
      object.baseRevisionId,
      specifiedType: const FullType(String),
    );
    yield r'changes';
    yield serializers.serialize(
      object.changes,
      specifiedType: const FullType(BuiltList, [FullType(ChangeView)]),
    );
    yield r'created_at';
    yield object.createdAt == null ? null : serializers.serialize(
      object.createdAt,
      specifiedType: const FullType.nullable(DateTime),
    );
    yield r'decided_at';
    yield object.decidedAt == null ? null : serializers.serialize(
      object.decidedAt,
      specifiedType: const FullType.nullable(DateTime),
    );
    yield r'id';
    yield serializers.serialize(
      object.id,
      specifiedType: const FullType(String),
    );
    yield r'published_revision_id';
    yield object.publishedRevisionId == null ? null : serializers.serialize(
      object.publishedRevisionId,
      specifiedType: const FullType.nullable(String),
    );
    yield r'scene_id';
    yield serializers.serialize(
      object.sceneId,
      specifiedType: const FullType(String),
    );
    yield r'scene_ordinal';
    yield serializers.serialize(
      object.sceneOrdinal,
      specifiedType: const FullType(int),
    );
    yield r'status';
    yield serializers.serialize(
      object.status,
      specifiedType: const FullType(RepairStatus),
    );
    yield r'text';
    yield serializers.serialize(
      object.text,
      specifiedType: const FullType(String),
    );
    yield r'unresolved';
    yield serializers.serialize(
      object.unresolved,
      specifiedType: const FullType(int),
    );
    yield r'words';
    yield serializers.serialize(
      object.words,
      specifiedType: const FullType(int),
    );
    yield r'words_added';
    yield serializers.serialize(
      object.wordsAdded,
      specifiedType: const FullType(int),
    );
    yield r'words_removed';
    yield serializers.serialize(
      object.wordsRemoved,
      specifiedType: const FullType(int),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    RepairDetail object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required RepairDetailBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'base_revision_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.baseRevisionId = valueDes;
          break;
        case r'changes':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(ChangeView)]),
          ) as BuiltList<ChangeView>;
          result.changes.replace(valueDes);
          break;
        case r'created_at':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(DateTime),
          ) as DateTime?;
          if (valueDes == null) continue;
          result.createdAt = valueDes;
          break;
        case r'decided_at':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(DateTime),
          ) as DateTime?;
          if (valueDes == null) continue;
          result.decidedAt = valueDes;
          break;
        case r'id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.id = valueDes;
          break;
        case r'published_revision_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.publishedRevisionId = valueDes;
          break;
        case r'scene_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.sceneId = valueDes;
          break;
        case r'scene_ordinal':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.sceneOrdinal = valueDes;
          break;
        case r'status':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(RepairStatus),
          ) as RepairStatus;
          result.status = valueDes;
          break;
        case r'text':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.text = valueDes;
          break;
        case r'unresolved':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.unresolved = valueDes;
          break;
        case r'words':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.words = valueDes;
          break;
        case r'words_added':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.wordsAdded = valueDes;
          break;
        case r'words_removed':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.wordsRemoved = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  RepairDetail deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = RepairDetailBuilder();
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


