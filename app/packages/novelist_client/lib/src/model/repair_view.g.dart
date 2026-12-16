// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'repair_view.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$RepairView extends RepairView {
  @override
  final String baseRevisionId;
  @override
  final DateTime? createdAt;
  @override
  final DateTime? decidedAt;
  @override
  final String id;
  @override
  final String? publishedRevisionId;
  @override
  final String sceneId;
  @override
  final int sceneOrdinal;
  @override
  final RepairStatus status;
  @override
  final int unresolved;
  @override
  final int words;

  factory _$RepairView([void Function(RepairViewBuilder)? updates]) =>
      (RepairViewBuilder()..update(updates))._build();

  _$RepairView._(
      {required this.baseRevisionId,
      this.createdAt,
      this.decidedAt,
      required this.id,
      this.publishedRevisionId,
      required this.sceneId,
      required this.sceneOrdinal,
      required this.status,
      required this.unresolved,
      required this.words})
      : super._();
  @override
  RepairView rebuild(void Function(RepairViewBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  RepairViewBuilder toBuilder() => RepairViewBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is RepairView &&
        baseRevisionId == other.baseRevisionId &&
        createdAt == other.createdAt &&
        decidedAt == other.decidedAt &&
        id == other.id &&
        publishedRevisionId == other.publishedRevisionId &&
        sceneId == other.sceneId &&
        sceneOrdinal == other.sceneOrdinal &&
        status == other.status &&
        unresolved == other.unresolved &&
        words == other.words;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, baseRevisionId.hashCode);
    _$hash = $jc(_$hash, createdAt.hashCode);
    _$hash = $jc(_$hash, decidedAt.hashCode);
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, publishedRevisionId.hashCode);
    _$hash = $jc(_$hash, sceneId.hashCode);
    _$hash = $jc(_$hash, sceneOrdinal.hashCode);
    _$hash = $jc(_$hash, status.hashCode);
    _$hash = $jc(_$hash, unresolved.hashCode);
    _$hash = $jc(_$hash, words.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'RepairView')
          ..add('baseRevisionId', baseRevisionId)
          ..add('createdAt', createdAt)
          ..add('decidedAt', decidedAt)
          ..add('id', id)
          ..add('publishedRevisionId', publishedRevisionId)
          ..add('sceneId', sceneId)
          ..add('sceneOrdinal', sceneOrdinal)
          ..add('status', status)
          ..add('unresolved', unresolved)
          ..add('words', words))
        .toString();
  }
}

class RepairViewBuilder implements Builder<RepairView, RepairViewBuilder> {
  _$RepairView? _$v;

  String? _baseRevisionId;
  String? get baseRevisionId => _$this._baseRevisionId;
  set baseRevisionId(String? baseRevisionId) =>
      _$this._baseRevisionId = baseRevisionId;

  DateTime? _createdAt;
  DateTime? get createdAt => _$this._createdAt;
  set createdAt(DateTime? createdAt) => _$this._createdAt = createdAt;

  DateTime? _decidedAt;
  DateTime? get decidedAt => _$this._decidedAt;
  set decidedAt(DateTime? decidedAt) => _$this._decidedAt = decidedAt;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  String? _publishedRevisionId;
  String? get publishedRevisionId => _$this._publishedRevisionId;
  set publishedRevisionId(String? publishedRevisionId) =>
      _$this._publishedRevisionId = publishedRevisionId;

  String? _sceneId;
  String? get sceneId => _$this._sceneId;
  set sceneId(String? sceneId) => _$this._sceneId = sceneId;

  int? _sceneOrdinal;
  int? get sceneOrdinal => _$this._sceneOrdinal;
  set sceneOrdinal(int? sceneOrdinal) => _$this._sceneOrdinal = sceneOrdinal;

  RepairStatus? _status;
  RepairStatus? get status => _$this._status;
  set status(RepairStatus? status) => _$this._status = status;

  int? _unresolved;
  int? get unresolved => _$this._unresolved;
  set unresolved(int? unresolved) => _$this._unresolved = unresolved;

  int? _words;
  int? get words => _$this._words;
  set words(int? words) => _$this._words = words;

  RepairViewBuilder() {
    RepairView._defaults(this);
  }

  RepairViewBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _baseRevisionId = $v.baseRevisionId;
      _createdAt = $v.createdAt;
      _decidedAt = $v.decidedAt;
      _id = $v.id;
      _publishedRevisionId = $v.publishedRevisionId;
      _sceneId = $v.sceneId;
      _sceneOrdinal = $v.sceneOrdinal;
      _status = $v.status;
      _unresolved = $v.unresolved;
      _words = $v.words;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(RepairView other) {
    _$v = other as _$RepairView;
  }

  @override
  void update(void Function(RepairViewBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  RepairView build() => _build();

  _$RepairView _build() {
    final _$result = _$v ??
        _$RepairView._(
          baseRevisionId: BuiltValueNullFieldError.checkNotNull(
              baseRevisionId, r'RepairView', 'baseRevisionId'),
          createdAt: createdAt,
          decidedAt: decidedAt,
          id: BuiltValueNullFieldError.checkNotNull(id, r'RepairView', 'id'),
          publishedRevisionId: publishedRevisionId,
          sceneId: BuiltValueNullFieldError.checkNotNull(
              sceneId, r'RepairView', 'sceneId'),
          sceneOrdinal: BuiltValueNullFieldError.checkNotNull(
              sceneOrdinal, r'RepairView', 'sceneOrdinal'),
          status: BuiltValueNullFieldError.checkNotNull(
              status, r'RepairView', 'status'),
          unresolved: BuiltValueNullFieldError.checkNotNull(
              unresolved, r'RepairView', 'unresolved'),
          words: BuiltValueNullFieldError.checkNotNull(
              words, r'RepairView', 'words'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
