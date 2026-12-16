//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'cause_view.g.dart';

/// CauseView
///
/// Properties:
/// * [ordinal] 
/// * [revisionId] - The revision of the edited scene that caused it.
/// * [sceneId] 
@BuiltValue()
abstract class CauseView implements Built<CauseView, CauseViewBuilder> {
  @BuiltValueField(wireName: r'ordinal')
  int? get ordinal;

  /// The revision of the edited scene that caused it.
  @BuiltValueField(wireName: r'revision_id')
  String get revisionId;

  @BuiltValueField(wireName: r'scene_id')
  String get sceneId;

  CauseView._();

  factory CauseView([void updates(CauseViewBuilder b)]) = _$CauseView;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(CauseViewBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<CauseView> get serializer => _$CauseViewSerializer();
}

class _$CauseViewSerializer implements PrimitiveSerializer<CauseView> {
  @override
  final Iterable<Type> types = const [CauseView, _$CauseView];

  @override
  final String wireName = r'CauseView';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    CauseView object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'ordinal';
    yield object.ordinal == null ? null : serializers.serialize(
      object.ordinal,
      specifiedType: const FullType.nullable(int),
    );
    yield r'revision_id';
    yield serializers.serialize(
      object.revisionId,
      specifiedType: const FullType(String),
    );
    yield r'scene_id';
    yield serializers.serialize(
      object.sceneId,
      specifiedType: const FullType(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    CauseView object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required CauseViewBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'ordinal':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(int),
          ) as int?;
          if (valueDes == null) continue;
          result.ordinal = valueDes;
          break;
        case r'revision_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.revisionId = valueDes;
          break;
        case r'scene_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.sceneId = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  CauseView deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = CauseViewBuilder();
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


