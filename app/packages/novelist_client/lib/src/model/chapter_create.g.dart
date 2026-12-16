// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'chapter_create.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ChapterCreate extends ChapterCreate {
  @override
  final String? outline;
  @override
  final String? title;

  factory _$ChapterCreate([void Function(ChapterCreateBuilder)? updates]) =>
      (ChapterCreateBuilder()..update(updates))._build();

  _$ChapterCreate._({this.outline, this.title}) : super._();
  @override
  ChapterCreate rebuild(void Function(ChapterCreateBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ChapterCreateBuilder toBuilder() => ChapterCreateBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ChapterCreate &&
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
    return (newBuiltValueToStringHelper(r'ChapterCreate')
          ..add('outline', outline)
          ..add('title', title))
        .toString();
  }
}

class ChapterCreateBuilder
    implements Builder<ChapterCreate, ChapterCreateBuilder> {
  _$ChapterCreate? _$v;

  String? _outline;
  String? get outline => _$this._outline;
  set outline(String? outline) => _$this._outline = outline;

  String? _title;
  String? get title => _$this._title;
  set title(String? title) => _$this._title = title;

  ChapterCreateBuilder() {
    ChapterCreate._defaults(this);
  }

  ChapterCreateBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _outline = $v.outline;
      _title = $v.title;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ChapterCreate other) {
    _$v = other as _$ChapterCreate;
  }

  @override
  void update(void Function(ChapterCreateBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ChapterCreate build() => _build();

  _$ChapterCreate _build() {
    final _$result = _$v ??
        _$ChapterCreate._(
          outline: outline,
          title: title,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
