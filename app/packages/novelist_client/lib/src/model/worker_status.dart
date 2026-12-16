//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:novelist_client/src/model/worker_view.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'worker_status.g.dart';

/// WorkerStatus
///
/// Properties:
/// * [alive] - At least one worker has sent a heartbeat recently.
/// * [aliveWithinSeconds] 
/// * [queuedJobs] - Jobs waiting for a worker.
/// * [runningJobs] 
/// * [workers] 
@BuiltValue()
abstract class WorkerStatus implements Built<WorkerStatus, WorkerStatusBuilder> {
  /// At least one worker has sent a heartbeat recently.
  @BuiltValueField(wireName: r'alive')
  bool get alive;

  @BuiltValueField(wireName: r'alive_within_seconds')
  int get aliveWithinSeconds;

  /// Jobs waiting for a worker.
  @BuiltValueField(wireName: r'queued_jobs')
  int get queuedJobs;

  @BuiltValueField(wireName: r'running_jobs')
  int get runningJobs;

  @BuiltValueField(wireName: r'workers')
  BuiltList<WorkerView> get workers;

  WorkerStatus._();

  factory WorkerStatus([void updates(WorkerStatusBuilder b)]) = _$WorkerStatus;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(WorkerStatusBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<WorkerStatus> get serializer => _$WorkerStatusSerializer();
}

class _$WorkerStatusSerializer implements PrimitiveSerializer<WorkerStatus> {
  @override
  final Iterable<Type> types = const [WorkerStatus, _$WorkerStatus];

  @override
  final String wireName = r'WorkerStatus';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    WorkerStatus object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'alive';
    yield serializers.serialize(
      object.alive,
      specifiedType: const FullType(bool),
    );
    yield r'alive_within_seconds';
    yield serializers.serialize(
      object.aliveWithinSeconds,
      specifiedType: const FullType(int),
    );
    yield r'queued_jobs';
    yield serializers.serialize(
      object.queuedJobs,
      specifiedType: const FullType(int),
    );
    yield r'running_jobs';
    yield serializers.serialize(
      object.runningJobs,
      specifiedType: const FullType(int),
    );
    yield r'workers';
    yield serializers.serialize(
      object.workers,
      specifiedType: const FullType(BuiltList, [FullType(WorkerView)]),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    WorkerStatus object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required WorkerStatusBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'alive':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.alive = valueDes;
          break;
        case r'alive_within_seconds':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.aliveWithinSeconds = valueDes;
          break;
        case r'queued_jobs':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.queuedJobs = valueDes;
          break;
        case r'running_jobs':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.runningJobs = valueDes;
          break;
        case r'workers':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(WorkerView)]),
          ) as BuiltList<WorkerView>;
          result.workers.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  WorkerStatus deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = WorkerStatusBuilder();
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


