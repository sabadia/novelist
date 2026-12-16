// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'revision_info.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$RevisionInfo extends RevisionInfo {
  @override
  final Author author;
  @override
  final String id;
  @override
  final bool isHead;
  @override
  final String? jobId;
  @override
  final String? parentId;
  @override
  final String sceneId;
  @override
  final int step;
  @override
  final int words;

  factory _$RevisionInfo([void Function(RevisionInfoBuilder)? updates]) =>
      (RevisionInfoBuilder()..update(updates))._build();

  _$RevisionInfo._(
      {required this.author,
      required this.id,
      required this.isHead,
      this.jobId,
      this.parentId,
      required this.sceneId,
      required this.step,
      required this.words})
      : super._();
  @override
  RevisionInfo rebuild(void Function(RevisionInfoBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  RevisionInfoBuilder toBuilder() => RevisionInfoBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is RevisionInfo &&
        author == other.author &&
        id == other.id &&
        isHead == other.isHead &&
        jobId == other.jobId &&
        parentId == other.parentId &&
        sceneId == other.sceneId &&
        step == other.step &&
        words == other.words;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, author.hashCode);
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, isHead.hashCode);
    _$hash = $jc(_$hash, jobId.hashCode);
    _$hash = $jc(_$hash, parentId.hashCode);
    _$hash = $jc(_$hash, sceneId.hashCode);
    _$hash = $jc(_$hash, step.hashCode);
    _$hash = $jc(_$hash, words.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'RevisionInfo')
          ..add('author', author)
          ..add('id', id)
          ..add('isHead', isHead)
          ..add('jobId', jobId)
          ..add('parentId', parentId)
          ..add('sceneId', sceneId)
          ..add('step', step)
          ..add('words', words))
        .toString();
  }
}

class RevisionInfoBuilder
    implements Builder<RevisionInfo, RevisionInfoBuilder> {
  _$RevisionInfo? _$v;

  Author? _author;
  Author? get author => _$this._author;
  set author(Author? author) => _$this._author = author;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  bool? _isHead;
  bool? get isHead => _$this._isHead;
  set isHead(bool? isHead) => _$this._isHead = isHead;

  String? _jobId;
  String? get jobId => _$this._jobId;
  set jobId(String? jobId) => _$this._jobId = jobId;

  String? _parentId;
  String? get parentId => _$this._parentId;
  set parentId(String? parentId) => _$this._parentId = parentId;

  String? _sceneId;
  String? get sceneId => _$this._sceneId;
  set sceneId(String? sceneId) => _$this._sceneId = sceneId;

  int? _step;
  int? get step => _$this._step;
  set step(int? step) => _$this._step = step;

  int? _words;
  int? get words => _$this._words;
  set words(int? words) => _$this._words = words;

  RevisionInfoBuilder() {
    RevisionInfo._defaults(this);
  }

  RevisionInfoBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _author = $v.author;
      _id = $v.id;
      _isHead = $v.isHead;
      _jobId = $v.jobId;
      _parentId = $v.parentId;
      _sceneId = $v.sceneId;
      _step = $v.step;
      _words = $v.words;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(RevisionInfo other) {
    _$v = other as _$RevisionInfo;
  }

  @override
  void update(void Function(RevisionInfoBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  RevisionInfo build() => _build();

  _$RevisionInfo _build() {
    final _$result = _$v ??
        _$RevisionInfo._(
          author: BuiltValueNullFieldError.checkNotNull(
              author, r'RevisionInfo', 'author'),
          id: BuiltValueNullFieldError.checkNotNull(id, r'RevisionInfo', 'id'),
          isHead: BuiltValueNullFieldError.checkNotNull(
              isHead, r'RevisionInfo', 'isHead'),
          jobId: jobId,
          parentId: parentId,
          sceneId: BuiltValueNullFieldError.checkNotNull(
              sceneId, r'RevisionInfo', 'sceneId'),
          step: BuiltValueNullFieldError.checkNotNull(
              step, r'RevisionInfo', 'step'),
          words: BuiltValueNullFieldError.checkNotNull(
              words, r'RevisionInfo', 'words'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
