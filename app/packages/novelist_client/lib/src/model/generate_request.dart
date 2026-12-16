//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'generate_request.g.dart';

/// GenerateRequest
///
/// Properties:
/// * [budgetUsd] 
/// * [chapters] - Chapter numbers to write; all if omitted.
/// * [forceEditor] 
/// * [gates] - For `gated`: pause after each `scene` and/or each `chapter`.
/// * [mode] - `gated` pauses where `gates` says; `cowrite` pauses before each scene so a person can direct it or write it, and the job then reads what they wrote.
@BuiltValue()
abstract class GenerateRequest implements Built<GenerateRequest, GenerateRequestBuilder> {
  @BuiltValueField(wireName: r'budget_usd')
  String? get budgetUsd;

  /// Chapter numbers to write; all if omitted.
  @BuiltValueField(wireName: r'chapters')
  BuiltList<int>? get chapters;

  @BuiltValueField(wireName: r'force_editor')
  bool? get forceEditor;

  /// For `gated`: pause after each `scene` and/or each `chapter`.
  @BuiltValueField(wireName: r'gates')
  BuiltList<GenerateRequestGatesEnum>? get gates;
  // enum gatesEnum {  scene,  chapter,  };

  /// `gated` pauses where `gates` says; `cowrite` pauses before each scene so a person can direct it or write it, and the job then reads what they wrote.
  @BuiltValueField(wireName: r'mode')
  GenerateRequestModeEnum? get mode;
  // enum modeEnum {  autonomous,  gated,  cowrite,  };

  GenerateRequest._();

  factory GenerateRequest([void updates(GenerateRequestBuilder b)]) = _$GenerateRequest;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(GenerateRequestBuilder b) => b
      ..forceEditor = false
      ..mode = GenerateRequestModeEnum.valueOf('autonomous');

  @BuiltValueSerializer(custom: true)
  static Serializer<GenerateRequest> get serializer => _$GenerateRequestSerializer();
}

class _$GenerateRequestSerializer implements PrimitiveSerializer<GenerateRequest> {
  @override
  final Iterable<Type> types = const [GenerateRequest, _$GenerateRequest];

  @override
  final String wireName = r'GenerateRequest';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    GenerateRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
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
        specifiedType: const FullType.nullable(BuiltList, [FullType(int)]),
      );
    }
    if (object.forceEditor != null) {
      yield r'force_editor';
      yield serializers.serialize(
        object.forceEditor,
        specifiedType: const FullType(bool),
      );
    }
    if (object.gates != null) {
      yield r'gates';
      yield serializers.serialize(
        object.gates,
        specifiedType: const FullType(BuiltList, [FullType(GenerateRequestGatesEnum)]),
      );
    }
    if (object.mode != null) {
      yield r'mode';
      yield serializers.serialize(
        object.mode,
        specifiedType: const FullType(GenerateRequestModeEnum),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    GenerateRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required GenerateRequestBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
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
            specifiedType: const FullType.nullable(BuiltList, [FullType(int)]),
          ) as BuiltList<int>?;
          if (valueDes == null) continue;
          result.chapters.replace(valueDes);
          break;
        case r'force_editor':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(bool),
          ) as bool?;
          if (valueDes == null) continue;
          result.forceEditor = valueDes;
          break;
        case r'gates':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(BuiltList, [FullType(GenerateRequestGatesEnum)]),
          ) as BuiltList<GenerateRequestGatesEnum>?;
          if (valueDes == null) continue;
          result.gates.replace(valueDes);
          break;
        case r'mode':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(GenerateRequestModeEnum),
          ) as GenerateRequestModeEnum?;
          if (valueDes == null) continue;
          result.mode = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  GenerateRequest deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = GenerateRequestBuilder();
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


class GenerateRequestGatesEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'scene')
  static const GenerateRequestGatesEnum scene = _$generateRequestGatesEnum_scene;
  @BuiltValueEnumConst(wireName: r'chapter')
  static const GenerateRequestGatesEnum chapter = _$generateRequestGatesEnum_chapter;

  static Serializer<GenerateRequestGatesEnum> get serializer => _$generateRequestGatesEnumSerializer;

  const GenerateRequestGatesEnum._(String name): super(name);

  static BuiltSet<GenerateRequestGatesEnum> get values => _$generateRequestGatesEnumValues;
  static GenerateRequestGatesEnum valueOf(String name) => _$generateRequestGatesEnumValueOf(name);
}

/// `gated` pauses where `gates` says; `cowrite` pauses before each scene so a person can direct it or write it, and the job then reads what they wrote.
class GenerateRequestModeEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'autonomous')
  static const GenerateRequestModeEnum autonomous = _$generateRequestModeEnum_autonomous;
  @BuiltValueEnumConst(wireName: r'gated')
  static const GenerateRequestModeEnum gated = _$generateRequestModeEnum_gated;
  @BuiltValueEnumConst(wireName: r'cowrite')
  static const GenerateRequestModeEnum cowrite = _$generateRequestModeEnum_cowrite;

  static Serializer<GenerateRequestModeEnum> get serializer => _$generateRequestModeEnumSerializer;

  const GenerateRequestModeEnum._(String name): super(name);

  static BuiltSet<GenerateRequestModeEnum> get values => _$generateRequestModeEnumValues;
  static GenerateRequestModeEnum valueOf(String name) => _$generateRequestModeEnumValueOf(name);
}

