//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'branch_create.g.dart';

/// BranchCreate
///
/// Properties:
/// * [atScene] - Keep scenes up to and including this one (their order in the novel, 1 is the first; 0 keeps none). Default: all of them.
/// * [fromBranch] - The branch to fork. Default: main.
/// * [name] - Letters, digits, `.`, `_` and `-`; unique.
@BuiltValue()
abstract class BranchCreate implements Built<BranchCreate, BranchCreateBuilder> {
  /// Keep scenes up to and including this one (their order in the novel, 1 is the first; 0 keeps none). Default: all of them.
  @BuiltValueField(wireName: r'at_scene')
  int? get atScene;

  /// The branch to fork. Default: main.
  @BuiltValueField(wireName: r'from_branch')
  String? get fromBranch;

  /// Letters, digits, `.`, `_` and `-`; unique.
  @BuiltValueField(wireName: r'name')
  String get name;

  BranchCreate._();

  factory BranchCreate([void updates(BranchCreateBuilder b)]) = _$BranchCreate;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(BranchCreateBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<BranchCreate> get serializer => _$BranchCreateSerializer();
}

class _$BranchCreateSerializer implements PrimitiveSerializer<BranchCreate> {
  @override
  final Iterable<Type> types = const [BranchCreate, _$BranchCreate];

  @override
  final String wireName = r'BranchCreate';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    BranchCreate object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.atScene != null) {
      yield r'at_scene';
      yield serializers.serialize(
        object.atScene,
        specifiedType: const FullType.nullable(int),
      );
    }
    if (object.fromBranch != null) {
      yield r'from_branch';
      yield serializers.serialize(
        object.fromBranch,
        specifiedType: const FullType.nullable(String),
      );
    }
    yield r'name';
    yield serializers.serialize(
      object.name,
      specifiedType: const FullType(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    BranchCreate object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required BranchCreateBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'at_scene':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(int),
          ) as int?;
          if (valueDes == null) continue;
          result.atScene = valueDes;
          break;
        case r'from_branch':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.fromBranch = valueDes;
          break;
        case r'name':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.name = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  BranchCreate deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = BranchCreateBuilder();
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


