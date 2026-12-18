// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'chapter_submission.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ChapterSubmission extends ChapterSubmission {
  @override
  final BuiltList<int>? sceneHeat;
  @override
  final BuiltList<String> scenes;
  @override
  final String summary;
  @override
  final String title;

  factory _$ChapterSubmission(
          [void Function(ChapterSubmissionBuilder)? updates]) =>
      (ChapterSubmissionBuilder()..update(updates))._build();

  _$ChapterSubmission._(
      {this.sceneHeat,
      required this.scenes,
      required this.summary,
      required this.title})
      : super._();
  @override
  ChapterSubmission rebuild(void Function(ChapterSubmissionBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ChapterSubmissionBuilder toBuilder() =>
      ChapterSubmissionBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ChapterSubmission &&
        sceneHeat == other.sceneHeat &&
        scenes == other.scenes &&
        summary == other.summary &&
        title == other.title;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, sceneHeat.hashCode);
    _$hash = $jc(_$hash, scenes.hashCode);
    _$hash = $jc(_$hash, summary.hashCode);
    _$hash = $jc(_$hash, title.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ChapterSubmission')
          ..add('sceneHeat', sceneHeat)
          ..add('scenes', scenes)
          ..add('summary', summary)
          ..add('title', title))
        .toString();
  }
}

class ChapterSubmissionBuilder
    implements Builder<ChapterSubmission, ChapterSubmissionBuilder> {
  _$ChapterSubmission? _$v;

  ListBuilder<int>? _sceneHeat;
  ListBuilder<int> get sceneHeat => _$this._sceneHeat ??= ListBuilder<int>();
  set sceneHeat(ListBuilder<int>? sceneHeat) => _$this._sceneHeat = sceneHeat;

  ListBuilder<String>? _scenes;
  ListBuilder<String> get scenes => _$this._scenes ??= ListBuilder<String>();
  set scenes(ListBuilder<String>? scenes) => _$this._scenes = scenes;

  String? _summary;
  String? get summary => _$this._summary;
  set summary(String? summary) => _$this._summary = summary;

  String? _title;
  String? get title => _$this._title;
  set title(String? title) => _$this._title = title;

  ChapterSubmissionBuilder() {
    ChapterSubmission._defaults(this);
  }

  ChapterSubmissionBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _sceneHeat = $v.sceneHeat?.toBuilder();
      _scenes = $v.scenes.toBuilder();
      _summary = $v.summary;
      _title = $v.title;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ChapterSubmission other) {
    _$v = other as _$ChapterSubmission;
  }

  @override
  void update(void Function(ChapterSubmissionBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ChapterSubmission build() => _build();

  _$ChapterSubmission _build() {
    _$ChapterSubmission _$result;
    try {
      _$result = _$v ??
          _$ChapterSubmission._(
            sceneHeat: _sceneHeat?.build(),
            scenes: scenes.build(),
            summary: BuiltValueNullFieldError.checkNotNull(
                summary, r'ChapterSubmission', 'summary'),
            title: BuiltValueNullFieldError.checkNotNull(
                title, r'ChapterSubmission', 'title'),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'sceneHeat';
        _sceneHeat?.build();
        _$failedField = 'scenes';
        scenes.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'ChapterSubmission', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
