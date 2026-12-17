// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'content_profile.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ContentProfile extends ContentProfile {
  @override
  final WordRange? chapterWords;
  @override
  final Dialect? dialect;
  @override
  final DialogueFormat? dialogueFormat;
  @override
  final Form? form;
  @override
  final Genre? genre;
  @override
  final BuiltSet<Lane>? lanes;
  @override
  final int? minAge;
  @override
  final Rating? rating;

  factory _$ContentProfile([void Function(ContentProfileBuilder)? updates]) =>
      (ContentProfileBuilder()..update(updates))._build();

  _$ContentProfile._(
      {this.chapterWords,
      this.dialect,
      this.dialogueFormat,
      this.form,
      this.genre,
      this.lanes,
      this.minAge,
      this.rating})
      : super._();
  @override
  ContentProfile rebuild(void Function(ContentProfileBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ContentProfileBuilder toBuilder() => ContentProfileBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ContentProfile &&
        chapterWords == other.chapterWords &&
        dialect == other.dialect &&
        dialogueFormat == other.dialogueFormat &&
        form == other.form &&
        genre == other.genre &&
        lanes == other.lanes &&
        minAge == other.minAge &&
        rating == other.rating;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, chapterWords.hashCode);
    _$hash = $jc(_$hash, dialect.hashCode);
    _$hash = $jc(_$hash, dialogueFormat.hashCode);
    _$hash = $jc(_$hash, form.hashCode);
    _$hash = $jc(_$hash, genre.hashCode);
    _$hash = $jc(_$hash, lanes.hashCode);
    _$hash = $jc(_$hash, minAge.hashCode);
    _$hash = $jc(_$hash, rating.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ContentProfile')
          ..add('chapterWords', chapterWords)
          ..add('dialect', dialect)
          ..add('dialogueFormat', dialogueFormat)
          ..add('form', form)
          ..add('genre', genre)
          ..add('lanes', lanes)
          ..add('minAge', minAge)
          ..add('rating', rating))
        .toString();
  }
}

class ContentProfileBuilder
    implements Builder<ContentProfile, ContentProfileBuilder> {
  _$ContentProfile? _$v;

  WordRangeBuilder? _chapterWords;
  WordRangeBuilder get chapterWords =>
      _$this._chapterWords ??= WordRangeBuilder();
  set chapterWords(WordRangeBuilder? chapterWords) =>
      _$this._chapterWords = chapterWords;

  Dialect? _dialect;
  Dialect? get dialect => _$this._dialect;
  set dialect(Dialect? dialect) => _$this._dialect = dialect;

  DialogueFormat? _dialogueFormat;
  DialogueFormat? get dialogueFormat => _$this._dialogueFormat;
  set dialogueFormat(DialogueFormat? dialogueFormat) =>
      _$this._dialogueFormat = dialogueFormat;

  Form? _form;
  Form? get form => _$this._form;
  set form(Form? form) => _$this._form = form;

  Genre? _genre;
  Genre? get genre => _$this._genre;
  set genre(Genre? genre) => _$this._genre = genre;

  SetBuilder<Lane>? _lanes;
  SetBuilder<Lane> get lanes => _$this._lanes ??= SetBuilder<Lane>();
  set lanes(SetBuilder<Lane>? lanes) => _$this._lanes = lanes;

  int? _minAge;
  int? get minAge => _$this._minAge;
  set minAge(int? minAge) => _$this._minAge = minAge;

  Rating? _rating;
  Rating? get rating => _$this._rating;
  set rating(Rating? rating) => _$this._rating = rating;

  ContentProfileBuilder() {
    ContentProfile._defaults(this);
  }

  ContentProfileBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _chapterWords = $v.chapterWords?.toBuilder();
      _dialect = $v.dialect;
      _dialogueFormat = $v.dialogueFormat;
      _form = $v.form;
      _genre = $v.genre;
      _lanes = $v.lanes?.toBuilder();
      _minAge = $v.minAge;
      _rating = $v.rating;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ContentProfile other) {
    _$v = other as _$ContentProfile;
  }

  @override
  void update(void Function(ContentProfileBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ContentProfile build() => _build();

  _$ContentProfile _build() {
    _$ContentProfile _$result;
    try {
      _$result = _$v ??
          _$ContentProfile._(
            chapterWords: _chapterWords?.build(),
            dialect: dialect,
            dialogueFormat: dialogueFormat,
            form: form,
            genre: genre,
            lanes: _lanes?.build(),
            minAge: minAge,
            rating: rating,
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'chapterWords';
        _chapterWords?.build();

        _$failedField = 'lanes';
        _lanes?.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'ContentProfile', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
