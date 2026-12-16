//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:novelist_client/src/model/job_status.dart';
import 'package:novelist_client/src/model/job_kind.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'job_view.g.dart';

/// JobView
///
/// Properties:
/// * [createdAt] 
/// * [errorCode] 
/// * [finishedAt] 
/// * [id] 
/// * [kind] 
/// * [novelId] 
/// * [status] 
/// * [waitingGate] - While `waiting_for_approval`, the gate to answer with `approve`: `bible`, `outline`, `scene` or `chapter`. Only `GET /v1/jobs/{id}` fills it.
@BuiltValue()
abstract class JobView implements Built<JobView, JobViewBuilder> {
  @BuiltValueField(wireName: r'created_at')
  DateTime? get createdAt;

  @BuiltValueField(wireName: r'error_code')
  String? get errorCode;

  @BuiltValueField(wireName: r'finished_at')
  DateTime? get finishedAt;

  @BuiltValueField(wireName: r'id')
  String get id;

  @BuiltValueField(wireName: r'kind')
  JobKind get kind;
  // enum kindEnum {  setup,  generate,  export,  repair,  revise,  };

  @BuiltValueField(wireName: r'novel_id')
  String get novelId;

  @BuiltValueField(wireName: r'status')
  JobStatus get status;
  // enum statusEnum {  queued,  running,  waiting_for_approval,  paused_for_budget,  succeeded,  failed,  cancelled,  };

  /// While `waiting_for_approval`, the gate to answer with `approve`: `bible`, `outline`, `scene` or `chapter`. Only `GET /v1/jobs/{id}` fills it.
  @BuiltValueField(wireName: r'waiting_gate')
  String? get waitingGate;

  JobView._();

  factory JobView([void updates(JobViewBuilder b)]) = _$JobView;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(JobViewBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<JobView> get serializer => _$JobViewSerializer();
}

class _$JobViewSerializer implements PrimitiveSerializer<JobView> {
  @override
  final Iterable<Type> types = const [JobView, _$JobView];

  @override
  final String wireName = r'JobView';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    JobView object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'created_at';
    yield object.createdAt == null ? null : serializers.serialize(
      object.createdAt,
      specifiedType: const FullType.nullable(DateTime),
    );
    yield r'error_code';
    yield object.errorCode == null ? null : serializers.serialize(
      object.errorCode,
      specifiedType: const FullType.nullable(String),
    );
    yield r'finished_at';
    yield object.finishedAt == null ? null : serializers.serialize(
      object.finishedAt,
      specifiedType: const FullType.nullable(DateTime),
    );
    yield r'id';
    yield serializers.serialize(
      object.id,
      specifiedType: const FullType(String),
    );
    yield r'kind';
    yield serializers.serialize(
      object.kind,
      specifiedType: const FullType(JobKind),
    );
    yield r'novel_id';
    yield serializers.serialize(
      object.novelId,
      specifiedType: const FullType(String),
    );
    yield r'status';
    yield serializers.serialize(
      object.status,
      specifiedType: const FullType(JobStatus),
    );
    if (object.waitingGate != null) {
      yield r'waiting_gate';
      yield serializers.serialize(
        object.waitingGate,
        specifiedType: const FullType.nullable(String),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    JobView object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required JobViewBuilder result,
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
        case r'error_code':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.errorCode = valueDes;
          break;
        case r'finished_at':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(DateTime),
          ) as DateTime?;
          if (valueDes == null) continue;
          result.finishedAt = valueDes;
          break;
        case r'id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.id = valueDes;
          break;
        case r'kind':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(JobKind),
          ) as JobKind;
          result.kind = valueDes;
          break;
        case r'novel_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.novelId = valueDes;
          break;
        case r'status':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(JobStatus),
          ) as JobStatus;
          result.status = valueDes;
          break;
        case r'waiting_gate':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.waitingGate = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  JobView deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = JobViewBuilder();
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


