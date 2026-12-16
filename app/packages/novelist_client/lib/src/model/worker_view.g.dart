// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'worker_view.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$WorkerView extends WorkerView {
  @override
  final DateTime beatAt;
  @override
  final String id;
  @override
  final DateTime startedAt;
  @override
  final String version;

  factory _$WorkerView([void Function(WorkerViewBuilder)? updates]) =>
      (WorkerViewBuilder()..update(updates))._build();

  _$WorkerView._(
      {required this.beatAt,
      required this.id,
      required this.startedAt,
      required this.version})
      : super._();
  @override
  WorkerView rebuild(void Function(WorkerViewBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  WorkerViewBuilder toBuilder() => WorkerViewBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is WorkerView &&
        beatAt == other.beatAt &&
        id == other.id &&
        startedAt == other.startedAt &&
        version == other.version;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, beatAt.hashCode);
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, startedAt.hashCode);
    _$hash = $jc(_$hash, version.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'WorkerView')
          ..add('beatAt', beatAt)
          ..add('id', id)
          ..add('startedAt', startedAt)
          ..add('version', version))
        .toString();
  }
}

class WorkerViewBuilder implements Builder<WorkerView, WorkerViewBuilder> {
  _$WorkerView? _$v;

  DateTime? _beatAt;
  DateTime? get beatAt => _$this._beatAt;
  set beatAt(DateTime? beatAt) => _$this._beatAt = beatAt;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  DateTime? _startedAt;
  DateTime? get startedAt => _$this._startedAt;
  set startedAt(DateTime? startedAt) => _$this._startedAt = startedAt;

  String? _version;
  String? get version => _$this._version;
  set version(String? version) => _$this._version = version;

  WorkerViewBuilder() {
    WorkerView._defaults(this);
  }

  WorkerViewBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _beatAt = $v.beatAt;
      _id = $v.id;
      _startedAt = $v.startedAt;
      _version = $v.version;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(WorkerView other) {
    _$v = other as _$WorkerView;
  }

  @override
  void update(void Function(WorkerViewBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  WorkerView build() => _build();

  _$WorkerView _build() {
    final _$result = _$v ??
        _$WorkerView._(
          beatAt: BuiltValueNullFieldError.checkNotNull(
              beatAt, r'WorkerView', 'beatAt'),
          id: BuiltValueNullFieldError.checkNotNull(id, r'WorkerView', 'id'),
          startedAt: BuiltValueNullFieldError.checkNotNull(
              startedAt, r'WorkerView', 'startedAt'),
          version: BuiltValueNullFieldError.checkNotNull(
              version, r'WorkerView', 'version'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
