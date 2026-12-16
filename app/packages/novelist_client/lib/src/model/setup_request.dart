//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'setup_request.g.dart';

/// SetupRequest
///
/// Properties:
/// * [brief] - What the novel is about.
/// * [budgetUsd] 
/// * [chapters] 
/// * [gateBible] - Pause for approval after the bible.
/// * [gateOutline] - Pause for approval after the outline.
/// * [scenesPerChapter] 
@BuiltValue()
abstract class SetupRequest implements Built<SetupRequest, SetupRequestBuilder> {
  /// What the novel is about.
  @BuiltValueField(wireName: r'brief')
  String get brief;

  @BuiltValueField(wireName: r'budget_usd')
  String? get budgetUsd;

  @BuiltValueField(wireName: r'chapters')
  int? get chapters;

  /// Pause for approval after the bible.
  @BuiltValueField(wireName: r'gate_bible')
  bool? get gateBible;

  /// Pause for approval after the outline.
  @BuiltValueField(wireName: r'gate_outline')
  bool? get gateOutline;

  @BuiltValueField(wireName: r'scenes_per_chapter')
  int? get scenesPerChapter;

  SetupRequest._();

  factory SetupRequest([void updates(SetupRequestBuilder b)]) = _$SetupRequest;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(SetupRequestBuilder b) => b
      ..chapters = 3
      ..gateBible = false
      ..gateOutline = false
      ..scenesPerChapter = 3;

  @BuiltValueSerializer(custom: true)
  static Serializer<SetupRequest> get serializer => _$SetupRequestSerializer();
}

class _$SetupRequestSerializer implements PrimitiveSerializer<SetupRequest> {
  @override
  final Iterable<Type> types = const [SetupRequest, _$SetupRequest];

  @override
  final String wireName = r'SetupRequest';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    SetupRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'brief';
    yield serializers.serialize(
      object.brief,
      specifiedType: const FullType(String),
    );
    if (object.budgetUsd != null) {
      yield r'budget_usd';
      yield serializers.serialize(
        object.budgetUsd,
        specifiedType: const FullType.nullable(String),
      );
    }
    if (object.chapters != null) {
      yield r'chapters';
      yield serializers.serialize(
        object.chapters,
        specifiedType: const FullType(int),
      );
    }
    if (object.gateBible != null) {
      yield r'gate_bible';
      yield serializers.serialize(
        object.gateBible,
        specifiedType: const FullType(bool),
      );
    }
    if (object.gateOutline != null) {
      yield r'gate_outline';
      yield serializers.serialize(
        object.gateOutline,
        specifiedType: const FullType(bool),
      );
    }
    if (object.scenesPerChapter != null) {
      yield r'scenes_per_chapter';
      yield serializers.serialize(
        object.scenesPerChapter,
        specifiedType: const FullType(int),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    SetupRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required SetupRequestBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'brief':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.brief = valueDes;
          break;
        case r'budget_usd':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.budgetUsd = valueDes;
          break;
        case r'chapters':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(int),
          ) as int?;
          if (valueDes == null) continue;
          result.chapters = valueDes;
          break;
        case r'gate_bible':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(bool),
          ) as bool?;
          if (valueDes == null) continue;
          result.gateBible = valueDes;
          break;
        case r'gate_outline':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(bool),
          ) as bool?;
          if (valueDes == null) continue;
          result.gateOutline = valueDes;
          break;
        case r'scenes_per_chapter':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(int),
          ) as int?;
          if (valueDes == null) continue;
          result.scenesPerChapter = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  SetupRequest deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = SetupRequestBuilder();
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


