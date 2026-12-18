// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'published.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$Published extends Published {
  @override
  final BuiltList<String> added;
  @override
  final int claims;
  @override
  final int marked;
  @override
  final int ordinal;
  @override
  final BuiltList<String> retracted;
  @override
  final String revisionId;
  @override
  final String sceneId;
  @override
  final int words;

  factory _$Published([void Function(PublishedBuilder)? updates]) =>
      (PublishedBuilder()..update(updates))._build();

  _$Published._(
      {required this.added,
      required this.claims,
      required this.marked,
      required this.ordinal,
      required this.retracted,
      required this.revisionId,
      required this.sceneId,
      required this.words})
      : super._();
  @override
  Published rebuild(void Function(PublishedBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  PublishedBuilder toBuilder() => PublishedBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is Published &&
        added == other.added &&
        claims == other.claims &&
        marked == other.marked &&
        ordinal == other.ordinal &&
        retracted == other.retracted &&
        revisionId == other.revisionId &&
        sceneId == other.sceneId &&
        words == other.words;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, added.hashCode);
    _$hash = $jc(_$hash, claims.hashCode);
    _$hash = $jc(_$hash, marked.hashCode);
    _$hash = $jc(_$hash, ordinal.hashCode);
    _$hash = $jc(_$hash, retracted.hashCode);
    _$hash = $jc(_$hash, revisionId.hashCode);
    _$hash = $jc(_$hash, sceneId.hashCode);
    _$hash = $jc(_$hash, words.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'Published')
          ..add('added', added)
          ..add('claims', claims)
          ..add('marked', marked)
          ..add('ordinal', ordinal)
          ..add('retracted', retracted)
          ..add('revisionId', revisionId)
          ..add('sceneId', sceneId)
          ..add('words', words))
        .toString();
  }
}

class PublishedBuilder implements Builder<Published, PublishedBuilder> {
  _$Published? _$v;

  ListBuilder<String>? _added;
  ListBuilder<String> get added => _$this._added ??= ListBuilder<String>();
  set added(ListBuilder<String>? added) => _$this._added = added;

  int? _claims;
  int? get claims => _$this._claims;
  set claims(int? claims) => _$this._claims = claims;

  int? _marked;
  int? get marked => _$this._marked;
  set marked(int? marked) => _$this._marked = marked;

  int? _ordinal;
  int? get ordinal => _$this._ordinal;
  set ordinal(int? ordinal) => _$this._ordinal = ordinal;

  ListBuilder<String>? _retracted;
  ListBuilder<String> get retracted =>
      _$this._retracted ??= ListBuilder<String>();
  set retracted(ListBuilder<String>? retracted) =>
      _$this._retracted = retracted;

  String? _revisionId;
  String? get revisionId => _$this._revisionId;
  set revisionId(String? revisionId) => _$this._revisionId = revisionId;

  String? _sceneId;
  String? get sceneId => _$this._sceneId;
  set sceneId(String? sceneId) => _$this._sceneId = sceneId;

  int? _words;
  int? get words => _$this._words;
  set words(int? words) => _$this._words = words;

  PublishedBuilder() {
    Published._defaults(this);
  }

  PublishedBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _added = $v.added.toBuilder();
      _claims = $v.claims;
      _marked = $v.marked;
      _ordinal = $v.ordinal;
      _retracted = $v.retracted.toBuilder();
      _revisionId = $v.revisionId;
      _sceneId = $v.sceneId;
      _words = $v.words;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(Published other) {
    _$v = other as _$Published;
  }

  @override
  void update(void Function(PublishedBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  Published build() => _build();

  _$Published _build() {
    _$Published _$result;
    try {
      _$result = _$v ??
          _$Published._(
            added: added.build(),
            claims: BuiltValueNullFieldError.checkNotNull(
                claims, r'Published', 'claims'),
            marked: BuiltValueNullFieldError.checkNotNull(
                marked, r'Published', 'marked'),
            ordinal: BuiltValueNullFieldError.checkNotNull(
                ordinal, r'Published', 'ordinal'),
            retracted: retracted.build(),
            revisionId: BuiltValueNullFieldError.checkNotNull(
                revisionId, r'Published', 'revisionId'),
            sceneId: BuiltValueNullFieldError.checkNotNull(
                sceneId, r'Published', 'sceneId'),
            words: BuiltValueNullFieldError.checkNotNull(
                words, r'Published', 'words'),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'added';
        added.build();

        _$failedField = 'retracted';
        retracted.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'Published', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
