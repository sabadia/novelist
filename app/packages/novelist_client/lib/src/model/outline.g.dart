// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'outline.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$Outline extends Outline {
  @override
  final BuiltList<ChapterView> chapters;

  factory _$Outline([void Function(OutlineBuilder)? updates]) =>
      (OutlineBuilder()..update(updates))._build();

  _$Outline._({required this.chapters}) : super._();
  @override
  Outline rebuild(void Function(OutlineBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  OutlineBuilder toBuilder() => OutlineBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is Outline && chapters == other.chapters;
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
    return (newBuiltValueToStringHelper(r'Outline')..add('chapters', chapters))
        .toString();
  }
}

class OutlineBuilder implements Builder<Outline, OutlineBuilder> {
  _$Outline? _$v;

  ListBuilder<ChapterView>? _chapters;
  ListBuilder<ChapterView> get chapters =>
      _$this._chapters ??= ListBuilder<ChapterView>();
  set chapters(ListBuilder<ChapterView>? chapters) =>
      _$this._chapters = chapters;

  OutlineBuilder() {
    Outline._defaults(this);
  }

  OutlineBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _chapters = $v.chapters.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(Outline other) {
    _$v = other as _$Outline;
  }

  @override
  void update(void Function(OutlineBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  Outline build() => _build();

  _$Outline _build() {
    _$Outline _$result;
    try {
      _$result = _$v ??
          _$Outline._(
            chapters: chapters.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'chapters';
        chapters.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'Outline', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
