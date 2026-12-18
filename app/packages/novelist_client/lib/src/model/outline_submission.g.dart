// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'outline_submission.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$OutlineSubmission extends OutlineSubmission {
  @override
  final BuiltList<ChapterSubmission> chapters;

  factory _$OutlineSubmission(
          [void Function(OutlineSubmissionBuilder)? updates]) =>
      (OutlineSubmissionBuilder()..update(updates))._build();

  _$OutlineSubmission._({required this.chapters}) : super._();
  @override
  OutlineSubmission rebuild(void Function(OutlineSubmissionBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  OutlineSubmissionBuilder toBuilder() =>
      OutlineSubmissionBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is OutlineSubmission && chapters == other.chapters;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, chapters.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'OutlineSubmission')
          ..add('chapters', chapters))
        .toString();
  }
}

class OutlineSubmissionBuilder
    implements Builder<OutlineSubmission, OutlineSubmissionBuilder> {
  _$OutlineSubmission? _$v;

  ListBuilder<ChapterSubmission>? _chapters;
  ListBuilder<ChapterSubmission> get chapters =>
      _$this._chapters ??= ListBuilder<ChapterSubmission>();
  set chapters(ListBuilder<ChapterSubmission>? chapters) =>
      _$this._chapters = chapters;

  OutlineSubmissionBuilder() {
    OutlineSubmission._defaults(this);
  }

  OutlineSubmissionBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _chapters = $v.chapters.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(OutlineSubmission other) {
    _$v = other as _$OutlineSubmission;
  }

  @override
  void update(void Function(OutlineSubmissionBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  OutlineSubmission build() => _build();

  _$OutlineSubmission _build() {
    _$OutlineSubmission _$result;
    try {
      _$result = _$v ??
          _$OutlineSubmission._(
            chapters: chapters.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'chapters';
        chapters.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'OutlineSubmission', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
