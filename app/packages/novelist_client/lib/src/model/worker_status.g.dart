// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'worker_status.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$WorkerStatus extends WorkerStatus {
  @override
  final bool alive;
  @override
  final int aliveWithinSeconds;
  @override
  final int queuedJobs;
  @override
  final int runningJobs;
  @override
  final BuiltList<WorkerView> workers;

  factory _$WorkerStatus([void Function(WorkerStatusBuilder)? updates]) =>
      (WorkerStatusBuilder()..update(updates))._build();

  _$WorkerStatus._(
      {required this.alive,
      required this.aliveWithinSeconds,
      required this.queuedJobs,
      required this.runningJobs,
      required this.workers})
      : super._();
  @override
  WorkerStatus rebuild(void Function(WorkerStatusBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  WorkerStatusBuilder toBuilder() => WorkerStatusBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is WorkerStatus &&
        alive == other.alive &&
        aliveWithinSeconds == other.aliveWithinSeconds &&
        queuedJobs == other.queuedJobs &&
        runningJobs == other.runningJobs &&
        workers == other.workers;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, alive.hashCode);
    _$hash = $jc(_$hash, aliveWithinSeconds.hashCode);
    _$hash = $jc(_$hash, queuedJobs.hashCode);
    _$hash = $jc(_$hash, runningJobs.hashCode);
    _$hash = $jc(_$hash, workers.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'WorkerStatus')
          ..add('alive', alive)
          ..add('aliveWithinSeconds', aliveWithinSeconds)
          ..add('queuedJobs', queuedJobs)
          ..add('runningJobs', runningJobs)
          ..add('workers', workers))
        .toString();
  }
}

class WorkerStatusBuilder
    implements Builder<WorkerStatus, WorkerStatusBuilder> {
  _$WorkerStatus? _$v;

  bool? _alive;
  bool? get alive => _$this._alive;
  set alive(bool? alive) => _$this._alive = alive;

  int? _aliveWithinSeconds;
  int? get aliveWithinSeconds => _$this._aliveWithinSeconds;
  set aliveWithinSeconds(int? aliveWithinSeconds) =>
      _$this._aliveWithinSeconds = aliveWithinSeconds;

  int? _queuedJobs;
  int? get queuedJobs => _$this._queuedJobs;
  set queuedJobs(int? queuedJobs) => _$this._queuedJobs = queuedJobs;

  int? _runningJobs;
  int? get runningJobs => _$this._runningJobs;
  set runningJobs(int? runningJobs) => _$this._runningJobs = runningJobs;

  ListBuilder<WorkerView>? _workers;
  ListBuilder<WorkerView> get workers =>
      _$this._workers ??= ListBuilder<WorkerView>();
  set workers(ListBuilder<WorkerView>? workers) => _$this._workers = workers;

  WorkerStatusBuilder() {
    WorkerStatus._defaults(this);
  }

  WorkerStatusBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _alive = $v.alive;
      _aliveWithinSeconds = $v.aliveWithinSeconds;
      _queuedJobs = $v.queuedJobs;
      _runningJobs = $v.runningJobs;
      _workers = $v.workers.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(WorkerStatus other) {
    _$v = other as _$WorkerStatus;
  }

  @override
  void update(void Function(WorkerStatusBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  WorkerStatus build() => _build();

  _$WorkerStatus _build() {
    _$WorkerStatus _$result;
    try {
      _$result = _$v ??
          _$WorkerStatus._(
            alive: BuiltValueNullFieldError.checkNotNull(
                alive, r'WorkerStatus', 'alive'),
            aliveWithinSeconds: BuiltValueNullFieldError.checkNotNull(
                aliveWithinSeconds, r'WorkerStatus', 'aliveWithinSeconds'),
            queuedJobs: BuiltValueNullFieldError.checkNotNull(
                queuedJobs, r'WorkerStatus', 'queuedJobs'),
            runningJobs: BuiltValueNullFieldError.checkNotNull(
                runningJobs, r'WorkerStatus', 'runningJobs'),
            workers: workers.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'workers';
        workers.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'WorkerStatus', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
