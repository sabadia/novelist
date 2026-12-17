// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'scene_view.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$SceneView extends SceneView {
  @override
  final Author? author;
  @override
  final String brief;
  @override
  final String chapterId;
  @override
  final int? heat;
  @override
  final String id;
  @override
  final int ordinal;
  @override
  final String? revisionId;
  @override
  final bool? stale;
  @override
  final int version;
  @override
  final int words;

  factory _$SceneView([void Function(SceneViewBuilder)? updates]) =>
      (SceneViewBuilder()..update(updates))._build();

  _$SceneView._(
      {this.author,
      required this.brief,
      required this.chapterId,
      this.heat,
      required this.id,
      required this.ordinal,
      this.revisionId,
      this.stale,
      required this.version,
      required this.words})
      : super._();
  @override
  SceneView rebuild(void Function(SceneViewBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  SceneViewBuilder toBuilder() => SceneViewBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is SceneView &&
        author == other.author &&
        brief == other.brief &&
        chapterId == other.chapterId &&
        heat == other.heat &&
        id == other.id &&
        ordinal == other.ordinal &&
        revisionId == other.revisionId &&
        stale == other.stale &&
        version == other.version &&
        words == other.words;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, author.hashCode);
    _$hash = $jc(_$hash, brief.hashCode);
    _$hash = $jc(_$hash, chapterId.hashCode);
    _$hash = $jc(_$hash, heat.hashCode);
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, ordinal.hashCode);
    _$hash = $jc(_$hash, revisionId.hashCode);
    _$hash = $jc(_$hash, stale.hashCode);
    _$hash = $jc(_$hash, version.hashCode);
    _$hash = $jc(_$hash, words.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'SceneView')
          ..add('author', author)
          ..add('brief', brief)
          ..add('chapterId', chapterId)
          ..add('heat', heat)
          ..add('id', id)
          ..add('ordinal', ordinal)
          ..add('revisionId', revisionId)
          ..add('stale', stale)
          ..add('version', version)
          ..add('words', words))
        .toString();
  }
}

class SceneViewBuilder implements Builder<SceneView, SceneViewBuilder> {
  _$SceneView? _$v;

  Author? _author;
  Author? get author => _$this._author;
  set author(Author? author) => _$this._author = author;

  String? _brief;
  String? get brief => _$this._brief;
  set brief(String? brief) => _$this._brief = brief;

  String? _chapterId;
  String? get chapterId => _$this._chapterId;
  set chapterId(String? chapterId) => _$this._chapterId = chapterId;

  int? _heat;
  int? get heat => _$this._heat;
  set heat(int? heat) => _$this._heat = heat;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  int? _ordinal;
  int? get ordinal => _$this._ordinal;
  set ordinal(int? ordinal) => _$this._ordinal = ordinal;

  String? _revisionId;
  String? get revisionId => _$this._revisionId;
  set revisionId(String? revisionId) => _$this._revisionId = revisionId;

  bool? _stale;
  bool? get stale => _$this._stale;
  set stale(bool? stale) => _$this._stale = stale;

  int? _version;
  int? get version => _$this._version;
  set version(int? version) => _$this._version = version;

  int? _words;
  int? get words => _$this._words;
  set words(int? words) => _$this._words = words;

  SceneViewBuilder() {
    SceneView._defaults(this);
  }

  SceneViewBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _author = $v.author;
      _brief = $v.brief;
      _chapterId = $v.chapterId;
      _heat = $v.heat;
      _id = $v.id;
      _ordinal = $v.ordinal;
      _revisionId = $v.revisionId;
      _stale = $v.stale;
      _version = $v.version;
      _words = $v.words;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(SceneView other) {
    _$v = other as _$SceneView;
  }

  @override
  void update(void Function(SceneViewBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  SceneView build() => _build();

  _$SceneView _build() {
    final _$result = _$v ??
        _$SceneView._(
          author: author,
          brief: BuiltValueNullFieldError.checkNotNull(
              brief, r'SceneView', 'brief'),
          chapterId: BuiltValueNullFieldError.checkNotNull(
              chapterId, r'SceneView', 'chapterId'),
          heat: heat,
          id: BuiltValueNullFieldError.checkNotNull(id, r'SceneView', 'id'),
          ordinal: BuiltValueNullFieldError.checkNotNull(
              ordinal, r'SceneView', 'ordinal'),
          revisionId: revisionId,
          stale: stale,
          version: BuiltValueNullFieldError.checkNotNull(
              version, r'SceneView', 'version'),
          words: BuiltValueNullFieldError.checkNotNull(
              words, r'SceneView', 'words'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
