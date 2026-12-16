// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'repair_detail.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$RepairDetail extends RepairDetail {
  @override
  final String baseRevisionId;
  @override
  final BuiltList<ChangeView> changes;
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
  final String text;
  @override
  final int unresolved;
  @override
  final int words;
  @override
  final int wordsAdded;
  @override
  final int wordsRemoved;

  factory _$RepairDetail([void Function(RepairDetailBuilder)? updates]) =>
      (RepairDetailBuilder()..update(updates))._build();

  _$RepairDetail._(
      {required this.baseRevisionId,
      required this.changes,
      this.createdAt,
      this.decidedAt,
      required this.id,
      this.publishedRevisionId,
      required this.sceneId,
      required this.sceneOrdinal,
      required this.status,
      required this.text,
      required this.unresolved,
      required this.words,
      required this.wordsAdded,
      required this.wordsRemoved})
      : super._();
  @override
  RepairDetail rebuild(void Function(RepairDetailBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  RepairDetailBuilder toBuilder() => RepairDetailBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is RepairDetail &&
        baseRevisionId == other.baseRevisionId &&
        changes == other.changes &&
        createdAt == other.createdAt &&
        decidedAt == other.decidedAt &&
        id == other.id &&
        publishedRevisionId == other.publishedRevisionId &&
        sceneId == other.sceneId &&
        sceneOrdinal == other.sceneOrdinal &&
        status == other.status &&
        text == other.text &&
        unresolved == other.unresolved &&
        words == other.words &&
        wordsAdded == other.wordsAdded &&
        wordsRemoved == other.wordsRemoved;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, baseRevisionId.hashCode);
    _$hash = $jc(_$hash, changes.hashCode);
    _$hash = $jc(_$hash, createdAt.hashCode);
    _$hash = $jc(_$hash, decidedAt.hashCode);
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, publishedRevisionId.hashCode);
    _$hash = $jc(_$hash, sceneId.hashCode);
    _$hash = $jc(_$hash, sceneOrdinal.hashCode);
    _$hash = $jc(_$hash, status.hashCode);
    _$hash = $jc(_$hash, text.hashCode);
    _$hash = $jc(_$hash, unresolved.hashCode);
    _$hash = $jc(_$hash, words.hashCode);
    _$hash = $jc(_$hash, wordsAdded.hashCode);
    _$hash = $jc(_$hash, wordsRemoved.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'RepairDetail')
          ..add('baseRevisionId', baseRevisionId)
          ..add('changes', changes)
          ..add('createdAt', createdAt)
          ..add('decidedAt', decidedAt)
          ..add('id', id)
          ..add('publishedRevisionId', publishedRevisionId)
          ..add('sceneId', sceneId)
          ..add('sceneOrdinal', sceneOrdinal)
          ..add('status', status)
          ..add('text', text)
          ..add('unresolved', unresolved)
          ..add('words', words)
          ..add('wordsAdded', wordsAdded)
          ..add('wordsRemoved', wordsRemoved))
        .toString();
  }
}

class RepairDetailBuilder
    implements Builder<RepairDetail, RepairDetailBuilder> {
  _$RepairDetail? _$v;

  String? _baseRevisionId;
  String? get baseRevisionId => _$this._baseRevisionId;
  set baseRevisionId(String? baseRevisionId) =>
      _$this._baseRevisionId = baseRevisionId;

  ListBuilder<ChangeView>? _changes;
  ListBuilder<ChangeView> get changes =>
      _$this._changes ??= ListBuilder<ChangeView>();
  set changes(ListBuilder<ChangeView>? changes) => _$this._changes = changes;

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

  String? _text;
  String? get text => _$this._text;
  set text(String? text) => _$this._text = text;

  int? _unresolved;
  int? get unresolved => _$this._unresolved;
  set unresolved(int? unresolved) => _$this._unresolved = unresolved;

  int? _words;
  int? get words => _$this._words;
  set words(int? words) => _$this._words = words;

  int? _wordsAdded;
  int? get wordsAdded => _$this._wordsAdded;
  set wordsAdded(int? wordsAdded) => _$this._wordsAdded = wordsAdded;

  int? _wordsRemoved;
  int? get wordsRemoved => _$this._wordsRemoved;
  set wordsRemoved(int? wordsRemoved) => _$this._wordsRemoved = wordsRemoved;

  RepairDetailBuilder() {
    RepairDetail._defaults(this);
  }

  RepairDetailBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _baseRevisionId = $v.baseRevisionId;
      _changes = $v.changes.toBuilder();
      _createdAt = $v.createdAt;
      _decidedAt = $v.decidedAt;
      _id = $v.id;
      _publishedRevisionId = $v.publishedRevisionId;
      _sceneId = $v.sceneId;
      _sceneOrdinal = $v.sceneOrdinal;
      _status = $v.status;
      _text = $v.text;
      _unresolved = $v.unresolved;
      _words = $v.words;
      _wordsAdded = $v.wordsAdded;
      _wordsRemoved = $v.wordsRemoved;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(RepairDetail other) {
    _$v = other as _$RepairDetail;
  }

  @override
  void update(void Function(RepairDetailBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  RepairDetail build() => _build();

  _$RepairDetail _build() {
    _$RepairDetail _$result;
    try {
      _$result = _$v ??
          _$RepairDetail._(
            baseRevisionId: BuiltValueNullFieldError.checkNotNull(
                baseRevisionId, r'RepairDetail', 'baseRevisionId'),
            changes: changes.build(),
            createdAt: createdAt,
            decidedAt: decidedAt,
            id: BuiltValueNullFieldError.checkNotNull(
                id, r'RepairDetail', 'id'),
            publishedRevisionId: publishedRevisionId,
            sceneId: BuiltValueNullFieldError.checkNotNull(
                sceneId, r'RepairDetail', 'sceneId'),
            sceneOrdinal: BuiltValueNullFieldError.checkNotNull(
                sceneOrdinal, r'RepairDetail', 'sceneOrdinal'),
            status: BuiltValueNullFieldError.checkNotNull(
                status, r'RepairDetail', 'status'),
            text: BuiltValueNullFieldError.checkNotNull(
                text, r'RepairDetail', 'text'),
            unresolved: BuiltValueNullFieldError.checkNotNull(
                unresolved, r'RepairDetail', 'unresolved'),
            words: BuiltValueNullFieldError.checkNotNull(
                words, r'RepairDetail', 'words'),
            wordsAdded: BuiltValueNullFieldError.checkNotNull(
                wordsAdded, r'RepairDetail', 'wordsAdded'),
            wordsRemoved: BuiltValueNullFieldError.checkNotNull(
                wordsRemoved, r'RepairDetail', 'wordsRemoved'),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'changes';
        changes.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'RepairDetail', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
