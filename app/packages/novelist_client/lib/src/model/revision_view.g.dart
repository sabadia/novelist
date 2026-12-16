// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'revision_view.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$RevisionView extends RevisionView {
  @override
  final Author author;
  @override
  final String id;
  @override
  final bool isHead;
  @override
  final String? jobId;
  @override
  final String language;
  @override
  final String? parentId;
  @override
  final String sceneId;
  @override
  final int step;
  @override
  final String text;
  @override
  final int words;

  factory _$RevisionView([void Function(RevisionViewBuilder)? updates]) =>
      (RevisionViewBuilder()..update(updates))._build();

  _$RevisionView._(
      {required this.author,
      required this.id,
      required this.isHead,
      this.jobId,
      required this.language,
      this.parentId,
      required this.sceneId,
      required this.step,
      required this.text,
      required this.words})
      : super._();
  @override
  RevisionView rebuild(void Function(RevisionViewBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  RevisionViewBuilder toBuilder() => RevisionViewBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is RevisionView &&
        author == other.author &&
        id == other.id &&
        isHead == other.isHead &&
        jobId == other.jobId &&
        language == other.language &&
        parentId == other.parentId &&
        sceneId == other.sceneId &&
        step == other.step &&
        text == other.text &&
        words == other.words;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, author.hashCode);
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, isHead.hashCode);
    _$hash = $jc(_$hash, jobId.hashCode);
    _$hash = $jc(_$hash, language.hashCode);
    _$hash = $jc(_$hash, parentId.hashCode);
    _$hash = $jc(_$hash, sceneId.hashCode);
    _$hash = $jc(_$hash, step.hashCode);
    _$hash = $jc(_$hash, text.hashCode);
    _$hash = $jc(_$hash, words.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'RevisionView')
          ..add('author', author)
          ..add('id', id)
          ..add('isHead', isHead)
          ..add('jobId', jobId)
          ..add('language', language)
          ..add('parentId', parentId)
          ..add('sceneId', sceneId)
          ..add('step', step)
          ..add('text', text)
          ..add('words', words))
        .toString();
  }
}

class RevisionViewBuilder
    implements Builder<RevisionView, RevisionViewBuilder> {
  _$RevisionView? _$v;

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

  String? _language;
  String? get language => _$this._language;
  set language(String? language) => _$this._language = language;

  String? _parentId;
  String? get parentId => _$this._parentId;
  set parentId(String? parentId) => _$this._parentId = parentId;

  String? _sceneId;
  String? get sceneId => _$this._sceneId;
  set sceneId(String? sceneId) => _$this._sceneId = sceneId;

  int? _step;
  int? get step => _$this._step;
  set step(int? step) => _$this._step = step;

  String? _text;
  String? get text => _$this._text;
  set text(String? text) => _$this._text = text;

  int? _words;
  int? get words => _$this._words;
  set words(int? words) => _$this._words = words;

  RevisionViewBuilder() {
    RevisionView._defaults(this);
  }

  RevisionViewBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _author = $v.author;
      _id = $v.id;
      _isHead = $v.isHead;
      _jobId = $v.jobId;
      _language = $v.language;
      _parentId = $v.parentId;
      _sceneId = $v.sceneId;
      _step = $v.step;
      _text = $v.text;
      _words = $v.words;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(RevisionView other) {
    _$v = other as _$RevisionView;
  }

  @override
  void update(void Function(RevisionViewBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  RevisionView build() => _build();

  _$RevisionView _build() {
    final _$result = _$v ??
        _$RevisionView._(
          author: BuiltValueNullFieldError.checkNotNull(
              author, r'RevisionView', 'author'),
          id: BuiltValueNullFieldError.checkNotNull(id, r'RevisionView', 'id'),
          isHead: BuiltValueNullFieldError.checkNotNull(
              isHead, r'RevisionView', 'isHead'),
          jobId: jobId,
          language: BuiltValueNullFieldError.checkNotNull(
              language, r'RevisionView', 'language'),
          parentId: parentId,
          sceneId: BuiltValueNullFieldError.checkNotNull(
              sceneId, r'RevisionView', 'sceneId'),
          step: BuiltValueNullFieldError.checkNotNull(
              step, r'RevisionView', 'step'),
          text: BuiltValueNullFieldError.checkNotNull(
              text, r'RevisionView', 'text'),
          words: BuiltValueNullFieldError.checkNotNull(
              words, r'RevisionView', 'words'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
