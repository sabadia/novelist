// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'job_status.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const JobStatus _$queued = const JobStatus._('queued');
const JobStatus _$running = const JobStatus._('running');
const JobStatus _$waitingForApproval = const JobStatus._('waitingForApproval');
const JobStatus _$pausedForBudget = const JobStatus._('pausedForBudget');
const JobStatus _$succeeded = const JobStatus._('succeeded');
const JobStatus _$failed = const JobStatus._('failed');
const JobStatus _$cancelled = const JobStatus._('cancelled');

JobStatus _$valueOf(String name) {
  switch (name) {
    case 'queued':
      return _$queued;
    case 'running':
      return _$running;
    case 'waitingForApproval':
      return _$waitingForApproval;
    case 'pausedForBudget':
      return _$pausedForBudget;
    case 'succeeded':
      return _$succeeded;
    case 'failed':
      return _$failed;
    case 'cancelled':
      return _$cancelled;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<JobStatus> _$values = BuiltSet<JobStatus>(const <JobStatus>[
  _$queued,
  _$running,
  _$waitingForApproval,
  _$pausedForBudget,
  _$succeeded,
  _$failed,
  _$cancelled,
]);

class _$JobStatusMeta {
  const _$JobStatusMeta();
  JobStatus get queued => _$queued;
  JobStatus get running => _$running;
  JobStatus get waitingForApproval => _$waitingForApproval;
  JobStatus get pausedForBudget => _$pausedForBudget;
  JobStatus get succeeded => _$succeeded;
  JobStatus get failed => _$failed;
  JobStatus get cancelled => _$cancelled;
  JobStatus valueOf(String name) => _$valueOf(name);
  BuiltSet<JobStatus> get values => _$values;
}

abstract class _$JobStatusMixin {
  // ignore: non_constant_identifier_names
  _$JobStatusMeta get JobStatus => const _$JobStatusMeta();
}

Serializer<JobStatus> _$jobStatusSerializer = _$JobStatusSerializer();

class _$JobStatusSerializer implements PrimitiveSerializer<JobStatus> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'queued': 'queued',
    'running': 'running',
    'waitingForApproval': 'waiting_for_approval',
    'pausedForBudget': 'paused_for_budget',
    'succeeded': 'succeeded',
    'failed': 'failed',
    'cancelled': 'cancelled',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'queued': 'queued',
    'running': 'running',
    'waiting_for_approval': 'waitingForApproval',
    'paused_for_budget': 'pausedForBudget',
    'succeeded': 'succeeded',
    'failed': 'failed',
    'cancelled': 'cancelled',
  };

  @override
  final Iterable<Type> types = const <Type>[JobStatus];
  @override
  final String wireName = 'JobStatus';

  @override
  Object serialize(Serializers serializers, JobStatus object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  JobStatus deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      JobStatus.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
