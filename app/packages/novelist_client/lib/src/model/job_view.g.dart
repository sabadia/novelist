// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'job_view.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$JobView extends JobView {
  @override
  final DateTime? createdAt;
  @override
  final String? errorCode;
  @override
  final DateTime? finishedAt;
  @override
  final String id;
  @override
  final JobKind kind;
  @override
  final String novelId;
  @override
  final JobStatus status;
  @override
  final String? waitingGate;

  factory _$JobView([void Function(JobViewBuilder)? updates]) =>
      (JobViewBuilder()..update(updates))._build();

  _$JobView._(
      {this.createdAt,
      this.errorCode,
      this.finishedAt,
      required this.id,
      required this.kind,
      required this.novelId,
      required this.status,
      this.waitingGate})
      : super._();
  @override
  JobView rebuild(void Function(JobViewBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  JobViewBuilder toBuilder() => JobViewBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is JobView &&
        createdAt == other.createdAt &&
        errorCode == other.errorCode &&
        finishedAt == other.finishedAt &&
        id == other.id &&
        kind == other.kind &&
        novelId == other.novelId &&
        status == other.status &&
        waitingGate == other.waitingGate;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, createdAt.hashCode);
    _$hash = $jc(_$hash, errorCode.hashCode);
    _$hash = $jc(_$hash, finishedAt.hashCode);
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, kind.hashCode);
    _$hash = $jc(_$hash, novelId.hashCode);
    _$hash = $jc(_$hash, status.hashCode);
    _$hash = $jc(_$hash, waitingGate.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'JobView')
          ..add('createdAt', createdAt)
          ..add('errorCode', errorCode)
          ..add('finishedAt', finishedAt)
          ..add('id', id)
          ..add('kind', kind)
          ..add('novelId', novelId)
          ..add('status', status)
          ..add('waitingGate', waitingGate))
        .toString();
  }
}

class JobViewBuilder implements Builder<JobView, JobViewBuilder> {
  _$JobView? _$v;

  DateTime? _createdAt;
  DateTime? get createdAt => _$this._createdAt;
  set createdAt(DateTime? createdAt) => _$this._createdAt = createdAt;

  String? _errorCode;
  String? get errorCode => _$this._errorCode;
  set errorCode(String? errorCode) => _$this._errorCode = errorCode;

  DateTime? _finishedAt;
  DateTime? get finishedAt => _$this._finishedAt;
  set finishedAt(DateTime? finishedAt) => _$this._finishedAt = finishedAt;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  JobKind? _kind;
  JobKind? get kind => _$this._kind;
  set kind(JobKind? kind) => _$this._kind = kind;

  String? _novelId;
  String? get novelId => _$this._novelId;
  set novelId(String? novelId) => _$this._novelId = novelId;

  JobStatus? _status;
  JobStatus? get status => _$this._status;
  set status(JobStatus? status) => _$this._status = status;

  String? _waitingGate;
  String? get waitingGate => _$this._waitingGate;
  set waitingGate(String? waitingGate) => _$this._waitingGate = waitingGate;

  JobViewBuilder() {
    JobView._defaults(this);
  }

  JobViewBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _createdAt = $v.createdAt;
      _errorCode = $v.errorCode;
      _finishedAt = $v.finishedAt;
      _id = $v.id;
      _kind = $v.kind;
      _novelId = $v.novelId;
      _status = $v.status;
      _waitingGate = $v.waitingGate;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(JobView other) {
    _$v = other as _$JobView;
  }

  @override
  void update(void Function(JobViewBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  JobView build() => _build();

  _$JobView _build() {
    final _$result = _$v ??
        _$JobView._(
          createdAt: createdAt,
          errorCode: errorCode,
          finishedAt: finishedAt,
          id: BuiltValueNullFieldError.checkNotNull(id, r'JobView', 'id'),
          kind: BuiltValueNullFieldError.checkNotNull(kind, r'JobView', 'kind'),
          novelId: BuiltValueNullFieldError.checkNotNull(
              novelId, r'JobView', 'novelId'),
          status: BuiltValueNullFieldError.checkNotNull(
              status, r'JobView', 'status'),
          waitingGate: waitingGate,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
