// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'chapter_patch.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ChapterPatch extends ChapterPatch {
  @override
  final String? outline;
  @override
  final String? title;

  factory _$ChapterPatch([void Function(ChapterPatchBuilder)? updates]) =>
      (ChapterPatchBuilder()..update(updates))._build();

  _$ChapterPatch._({this.outline, this.title}) : super._();
  @override
  ChapterPatch rebuild(void Function(ChapterPatchBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ChapterPatchBuilder toBuilder() => ChapterPatchBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ChapterPatch &&
        outline == other.outline &&
        title == other.title;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, outline.hashCode);
    _$hash = $jc(_$hash, title.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ChapterPatch')
          ..add('outline', outline)
          ..add('title', title))
        .toString();
  }
}

class ChapterPatchBuilder
    implements Builder<ChapterPatch, ChapterPatchBuilder> {
  _$ChapterPatch? _$v;

  String? _outline;
  String? get outline => _$this._outline;
  set outline(String? outline) => _$this._outline = outline;

  String? _title;
  String? get title => _$this._title;
  set title(String? title) => _$this._title = title;

  ChapterPatchBuilder() {
    ChapterPatch._defaults(this);
  }

  ChapterPatchBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _outline = $v.outline;
      _title = $v.title;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ChapterPatch other) {
    _$v = other as _$ChapterPatch;
  }

  @override
  void update(void Function(ChapterPatchBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ChapterPatch build() => _build();

  _$ChapterPatch _build() {
    final _$result = _$v ??
        _$ChapterPatch._(
          outline: outline,
          title: title,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
