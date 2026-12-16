//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'branch_view.g.dart';

/// BranchView
///
/// Properties:
/// * [createdAt] 
/// * [forkedAtScene] - The last scene it shares with its parent; null if it shares them all.
/// * [id] 
/// * [name] 
/// * [parent] - The branch it was forked from; null for main.
/// * [scenesWithProse] 
@BuiltValue()
abstract class BranchView implements Built<BranchView, BranchViewBuilder> {
  @BuiltValueField(wireName: r'created_at')
  DateTime? get createdAt;

  /// The last scene it shares with its parent; null if it shares them all.
  @BuiltValueField(wireName: r'forked_at_scene')
  int? get forkedAtScene;

  @BuiltValueField(wireName: r'id')
  String get id;

  @BuiltValueField(wireName: r'name')
  String get name;

  /// The branch it was forked from; null for main.
  @BuiltValueField(wireName: r'parent')
  String? get parent;

  @BuiltValueField(wireName: r'scenes_with_prose')
  int get scenesWithProse;

  BranchView._();

  factory BranchView([void updates(BranchViewBuilder b)]) = _$BranchView;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(BranchViewBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<BranchView> get serializer => _$BranchViewSerializer();
}

class _$BranchViewSerializer implements PrimitiveSerializer<BranchView> {
  @override
  final Iterable<Type> types = const [BranchView, _$BranchView];

  @override
  final String wireName = r'BranchView';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    BranchView object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.createdAt != null) {
      yield r'created_at';
      yield serializers.serialize(
        object.createdAt,
        specifiedType: const FullType.nullable(DateTime),
      );
    }
    yield r'forked_at_scene';
    yield object.forkedAtScene == null ? null : serializers.serialize(
      object.forkedAtScene,
      specifiedType: const FullType.nullable(int),
    );
    yield r'id';
    yield serializers.serialize(
      object.id,
      specifiedType: const FullType(String),
    );
    yield r'name';
    yield serializers.serialize(
      object.name,
      specifiedType: const FullType(String),
    );
    yield r'parent';
    yield object.parent == null ? null : serializers.serialize(
      object.parent,
      specifiedType: const FullType.nullable(String),
    );
    yield r'scenes_with_prose';
    yield serializers.serialize(
      object.scenesWithProse,
      specifiedType: const FullType(int),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    BranchView object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required BranchViewBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'created_at':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(DateTime),
          ) as DateTime?;
          if (valueDes == null) continue;
          result.createdAt = valueDes;
          break;
        case r'forked_at_scene':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(int),
          ) as int?;
          if (valueDes == null) continue;
          result.forkedAtScene = valueDes;
          break;
        case r'id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.id = valueDes;
          break;
        case r'name':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.name = valueDes;
          break;
        case r'parent':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.parent = valueDes;
          break;
        case r'scenes_with_prose':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.scenesWithProse = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  BranchView deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = BranchViewBuilder();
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


