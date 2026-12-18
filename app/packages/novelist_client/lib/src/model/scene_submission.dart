//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:novelist_client/src/model/claim.dart';
import 'package:built_collection/built_collection.dart';
import 'package:novelist_client/src/model/review_finding.dart';
import 'package:novelist_client/src/model/scene_delta.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'scene_submission.g.dart';

/// An outside agent's prose and what it read from it (a NUL character is refused).
///
/// Properties:
/// * [claims] - The extractor's answer: new facts, each with a quote copied from the text.
/// * [delta] - The extractor's account of who appears and what is used.
/// * [findings] - The validator's answer to the review tasks; leave out if not reviewed.
/// * [prose] - The scene's text. Leave it out to read the scene's current text (one a person changed) into canon without rewriting it.
/// * [suspicionFindings] - The answer to the suspicion task. An answer with no contradicting finding dismisses the suspicions.
@BuiltValue()
abstract class SceneSubmission implements Built<SceneSubmission, SceneSubmissionBuilder> {
  /// The extractor's answer: new facts, each with a quote copied from the text.
  @BuiltValueField(wireName: r'claims')
  BuiltList<Claim>? get claims;

  /// The extractor's account of who appears and what is used.
  @BuiltValueField(wireName: r'delta')
  SceneDelta? get delta;

  /// The validator's answer to the review tasks; leave out if not reviewed.
  @BuiltValueField(wireName: r'findings')
  BuiltList<ReviewFinding>? get findings;

  /// The scene's text. Leave it out to read the scene's current text (one a person changed) into canon without rewriting it.
  @BuiltValueField(wireName: r'prose')
  String? get prose;

  /// The answer to the suspicion task. An answer with no contradicting finding dismisses the suspicions.
  @BuiltValueField(wireName: r'suspicion_findings')
  BuiltList<ReviewFinding>? get suspicionFindings;

  SceneSubmission._();

  factory SceneSubmission([void updates(SceneSubmissionBuilder b)]) = _$SceneSubmission;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(SceneSubmissionBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<SceneSubmission> get serializer => _$SceneSubmissionSerializer();
}

class _$SceneSubmissionSerializer implements PrimitiveSerializer<SceneSubmission> {
  @override
  final Iterable<Type> types = const [SceneSubmission, _$SceneSubmission];

  @override
  final String wireName = r'SceneSubmission';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    SceneSubmission object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.claims != null) {
      yield r'claims';
      yield serializers.serialize(
        object.claims,
        specifiedType: const FullType(BuiltList, [FullType(Claim)]),
      );
    }
    if (object.delta != null) {
      yield r'delta';
      yield serializers.serialize(
        object.delta,
        specifiedType: const FullType.nullable(SceneDelta),
      );
    }
    if (object.findings != null) {
      yield r'findings';
      yield serializers.serialize(
        object.findings,
        specifiedType: const FullType.nullable(BuiltList, [FullType(ReviewFinding)]),
      );
    }
    if (object.prose != null) {
      yield r'prose';
      yield serializers.serialize(
        object.prose,
        specifiedType: const FullType.nullable(String),
      );
    }
    if (object.suspicionFindings != null) {
      yield r'suspicion_findings';
      yield serializers.serialize(
        object.suspicionFindings,
        specifiedType: const FullType.nullable(BuiltList, [FullType(ReviewFinding)]),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    SceneSubmission object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required SceneSubmissionBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'claims':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(BuiltList, [FullType(Claim)]),
          ) as BuiltList<Claim>?;
          if (valueDes == null) continue;
          result.claims.replace(valueDes);
          break;
        case r'delta':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(SceneDelta),
          ) as SceneDelta?;
          if (valueDes == null) continue;
          result.delta.replace(valueDes);
          break;
        case r'findings':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(BuiltList, [FullType(ReviewFinding)]),
          ) as BuiltList<ReviewFinding>?;
          if (valueDes == null) continue;
          result.findings.replace(valueDes);
          break;
        case r'prose':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.prose = valueDes;
          break;
        case r'suspicion_findings':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(BuiltList, [FullType(ReviewFinding)]),
          ) as BuiltList<ReviewFinding>?;
          if (valueDes == null) continue;
          result.suspicionFindings.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  SceneSubmission deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = SceneSubmissionBuilder();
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


