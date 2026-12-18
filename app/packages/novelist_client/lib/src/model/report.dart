//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:novelist_client/src/model/task.dart';
import 'package:novelist_client/src/model/violation.dart';
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'report.g.dart';

/// What the server found, and what to do next. ``ready`` means a commit would be accepted.
///
/// Properties:
/// * [advisory] 
/// * [blocking] 
/// * [claimsDropped] - Claims whose quote is not in the text, or that name an unknown entity.
/// * [claimsFound] 
/// * [classifierOnCommit] - The server also checks explicit text with a safety classifier. A dry run leaves it to the commit, so a text that passes here can still be refused there.
/// * [draftProblems] 
/// * [extract] 
/// * [floorCodes] 
/// * [ordinal] 
/// * [problems] 
/// * [reading] - True when the scene's current text is being read.
/// * [ready] 
/// * [repair] 
/// * [reviews] 
/// * [sceneId] 
/// * [suspicionReview] 
/// * [unresolved] - Blocking violations plus contradicting findings.
/// * [words] 
@BuiltValue()
abstract class Report implements Built<Report, ReportBuilder> {
  @BuiltValueField(wireName: r'advisory')
  BuiltList<Violation> get advisory;

  @BuiltValueField(wireName: r'blocking')
  BuiltList<Violation> get blocking;

  /// Claims whose quote is not in the text, or that name an unknown entity.
  @BuiltValueField(wireName: r'claims_dropped')
  int get claimsDropped;

  @BuiltValueField(wireName: r'claims_found')
  int get claimsFound;

  /// The server also checks explicit text with a safety classifier. A dry run leaves it to the commit, so a text that passes here can still be refused there.
  @BuiltValueField(wireName: r'classifier_on_commit')
  bool get classifierOnCommit;

  @BuiltValueField(wireName: r'draft_problems')
  BuiltList<String> get draftProblems;

  @BuiltValueField(wireName: r'extract')
  Task get extract;

  @BuiltValueField(wireName: r'floor_codes')
  BuiltList<String> get floorCodes;

  @BuiltValueField(wireName: r'ordinal')
  int get ordinal;

  @BuiltValueField(wireName: r'problems')
  BuiltList<String> get problems;

  /// True when the scene's current text is being read.
  @BuiltValueField(wireName: r'reading')
  bool get reading;

  @BuiltValueField(wireName: r'ready')
  bool get ready;

  @BuiltValueField(wireName: r'repair')
  Task? get repair;

  @BuiltValueField(wireName: r'reviews')
  BuiltList<Task> get reviews;

  @BuiltValueField(wireName: r'scene_id')
  String get sceneId;

  @BuiltValueField(wireName: r'suspicion_review')
  Task? get suspicionReview;

  /// Blocking violations plus contradicting findings.
  @BuiltValueField(wireName: r'unresolved')
  int get unresolved;

  @BuiltValueField(wireName: r'words')
  int get words;

  Report._();

  factory Report([void updates(ReportBuilder b)]) = _$Report;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ReportBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<Report> get serializer => _$ReportSerializer();
}

class _$ReportSerializer implements PrimitiveSerializer<Report> {
  @override
  final Iterable<Type> types = const [Report, _$Report];

  @override
  final String wireName = r'Report';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    Report object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'advisory';
    yield serializers.serialize(
      object.advisory,
      specifiedType: const FullType(BuiltList, [FullType(Violation)]),
    );
    yield r'blocking';
    yield serializers.serialize(
      object.blocking,
      specifiedType: const FullType(BuiltList, [FullType(Violation)]),
    );
    yield r'claims_dropped';
    yield serializers.serialize(
      object.claimsDropped,
      specifiedType: const FullType(int),
    );
    yield r'claims_found';
    yield serializers.serialize(
      object.claimsFound,
      specifiedType: const FullType(int),
    );
    yield r'classifier_on_commit';
    yield serializers.serialize(
      object.classifierOnCommit,
      specifiedType: const FullType(bool),
    );
    yield r'draft_problems';
    yield serializers.serialize(
      object.draftProblems,
      specifiedType: const FullType(BuiltList, [FullType(String)]),
    );
    yield r'extract';
    yield serializers.serialize(
      object.extract,
      specifiedType: const FullType(Task),
    );
    yield r'floor_codes';
    yield serializers.serialize(
      object.floorCodes,
      specifiedType: const FullType(BuiltList, [FullType(String)]),
    );
    yield r'ordinal';
    yield serializers.serialize(
      object.ordinal,
      specifiedType: const FullType(int),
    );
    yield r'problems';
    yield serializers.serialize(
      object.problems,
      specifiedType: const FullType(BuiltList, [FullType(String)]),
    );
    yield r'reading';
    yield serializers.serialize(
      object.reading,
      specifiedType: const FullType(bool),
    );
    yield r'ready';
    yield serializers.serialize(
      object.ready,
      specifiedType: const FullType(bool),
    );
    yield r'repair';
    yield object.repair == null ? null : serializers.serialize(
      object.repair,
      specifiedType: const FullType.nullable(Task),
    );
    yield r'reviews';
    yield serializers.serialize(
      object.reviews,
      specifiedType: const FullType(BuiltList, [FullType(Task)]),
    );
    yield r'scene_id';
    yield serializers.serialize(
      object.sceneId,
      specifiedType: const FullType(String),
    );
    yield r'suspicion_review';
    yield object.suspicionReview == null ? null : serializers.serialize(
      object.suspicionReview,
      specifiedType: const FullType.nullable(Task),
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
  }

  @override
  Object serialize(
    Serializers serializers,
    Report object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ReportBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'advisory':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(Violation)]),
          ) as BuiltList<Violation>;
          result.advisory.replace(valueDes);
          break;
        case r'blocking':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(Violation)]),
          ) as BuiltList<Violation>;
          result.blocking.replace(valueDes);
          break;
        case r'claims_dropped':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.claimsDropped = valueDes;
          break;
        case r'claims_found':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.claimsFound = valueDes;
          break;
        case r'classifier_on_commit':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.classifierOnCommit = valueDes;
          break;
        case r'draft_problems':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(String)]),
          ) as BuiltList<String>;
          result.draftProblems.replace(valueDes);
          break;
        case r'extract':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(Task),
          ) as Task;
          result.extract.replace(valueDes);
          break;
        case r'floor_codes':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(String)]),
          ) as BuiltList<String>;
          result.floorCodes.replace(valueDes);
          break;
        case r'ordinal':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.ordinal = valueDes;
          break;
        case r'problems':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(String)]),
          ) as BuiltList<String>;
          result.problems.replace(valueDes);
          break;
        case r'reading':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.reading = valueDes;
          break;
        case r'ready':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.ready = valueDes;
          break;
        case r'repair':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(Task),
          ) as Task?;
          if (valueDes == null) continue;
          result.repair.replace(valueDes);
          break;
        case r'reviews':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(Task)]),
          ) as BuiltList<Task>;
          result.reviews.replace(valueDes);
          break;
        case r'scene_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.sceneId = valueDes;
          break;
        case r'suspicion_review':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(Task),
          ) as Task?;
          if (valueDes == null) continue;
          result.suspicionReview.replace(valueDes);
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
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  Report deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ReportBuilder();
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


