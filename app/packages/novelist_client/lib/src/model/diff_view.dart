//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:novelist_client/src/model/change_view.dart';
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'diff_view.g.dart';

/// DiffView
///
/// Properties:
/// * [after] 
/// * [before] - Revision the left side is; null for empty prose.
/// * [changes] 
/// * [unchanged] - True when the two versions have the same paragraphs.
/// * [wordsAdded] 
/// * [wordsRemoved] 
@BuiltValue()
abstract class DiffView implements Built<DiffView, DiffViewBuilder> {
  @BuiltValueField(wireName: r'after')
  String get after;

  /// Revision the left side is; null for empty prose.
  @BuiltValueField(wireName: r'before')
  String? get before;

  @BuiltValueField(wireName: r'changes')
  BuiltList<ChangeView> get changes;

  /// True when the two versions have the same paragraphs.
  @BuiltValueField(wireName: r'unchanged')
  bool get unchanged;

  @BuiltValueField(wireName: r'words_added')
  int get wordsAdded;

  @BuiltValueField(wireName: r'words_removed')
  int get wordsRemoved;

  DiffView._();

  factory DiffView([void updates(DiffViewBuilder b)]) = _$DiffView;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(DiffViewBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<DiffView> get serializer => _$DiffViewSerializer();
}

class _$DiffViewSerializer implements PrimitiveSerializer<DiffView> {
  @override
  final Iterable<Type> types = const [DiffView, _$DiffView];

  @override
  final String wireName = r'DiffView';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    DiffView object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'after';
    yield serializers.serialize(
      object.after,
      specifiedType: const FullType(String),
    );
    yield r'before';
    yield object.before == null ? null : serializers.serialize(
      object.before,
      specifiedType: const FullType.nullable(String),
    );
    yield r'changes';
    yield serializers.serialize(
      object.changes,
      specifiedType: const FullType(BuiltList, [FullType(ChangeView)]),
    );
    yield r'unchanged';
    yield serializers.serialize(
      object.unchanged,
      specifiedType: const FullType(bool),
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
    DiffView object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required DiffViewBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'after':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.after = valueDes;
          break;
        case r'before':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.before = valueDes;
          break;
        case r'changes':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(ChangeView)]),
          ) as BuiltList<ChangeView>;
          result.changes.replace(valueDes);
          break;
        case r'unchanged':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.unchanged = valueDes;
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
  DiffView deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = DiffViewBuilder();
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


