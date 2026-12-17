// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'novel_patch.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$NovelPatch extends NovelPatch {
  @override
  final BuiltList<String>? arcs;
  @override
  final ContentProfile? content;
  @override
  final String? premise;
  @override
  final String? styleGuide;
  @override
  final String? title;
  @override
  final BuiltList<String>? worldRules;

  factory _$NovelPatch([void Function(NovelPatchBuilder)? updates]) =>
      (NovelPatchBuilder()..update(updates))._build();

  _$NovelPatch._(
      {this.arcs,
      this.content,
      this.premise,
      this.styleGuide,
      this.title,
      this.worldRules})
      : super._();
  @override
  NovelPatch rebuild(void Function(NovelPatchBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  NovelPatchBuilder toBuilder() => NovelPatchBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is NovelPatch &&
        arcs == other.arcs &&
        content == other.content &&
        premise == other.premise &&
        styleGuide == other.styleGuide &&
        title == other.title &&
        worldRules == other.worldRules;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, arcs.hashCode);
    _$hash = $jc(_$hash, content.hashCode);
    _$hash = $jc(_$hash, premise.hashCode);
    _$hash = $jc(_$hash, styleGuide.hashCode);
    _$hash = $jc(_$hash, title.hashCode);
    _$hash = $jc(_$hash, worldRules.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'NovelPatch')
          ..add('arcs', arcs)
          ..add('content', content)
          ..add('premise', premise)
          ..add('styleGuide', styleGuide)
          ..add('title', title)
          ..add('worldRules', worldRules))
        .toString();
  }
}

class NovelPatchBuilder implements Builder<NovelPatch, NovelPatchBuilder> {
  _$NovelPatch? _$v;

  ListBuilder<String>? _arcs;
  ListBuilder<String> get arcs => _$this._arcs ??= ListBuilder<String>();
  set arcs(ListBuilder<String>? arcs) => _$this._arcs = arcs;

  ContentProfileBuilder? _content;
  ContentProfileBuilder get content =>
      _$this._content ??= ContentProfileBuilder();
  set content(ContentProfileBuilder? content) => _$this._content = content;

  String? _premise;
  String? get premise => _$this._premise;
  set premise(String? premise) => _$this._premise = premise;

  String? _styleGuide;
  String? get styleGuide => _$this._styleGuide;
  set styleGuide(String? styleGuide) => _$this._styleGuide = styleGuide;

  String? _title;
  String? get title => _$this._title;
  set title(String? title) => _$this._title = title;

  ListBuilder<String>? _worldRules;
  ListBuilder<String> get worldRules =>
      _$this._worldRules ??= ListBuilder<String>();
  set worldRules(ListBuilder<String>? worldRules) =>
      _$this._worldRules = worldRules;

  NovelPatchBuilder() {
    NovelPatch._defaults(this);
  }

  NovelPatchBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _arcs = $v.arcs?.toBuilder();
      _content = $v.content?.toBuilder();
      _premise = $v.premise;
      _styleGuide = $v.styleGuide;
      _title = $v.title;
      _worldRules = $v.worldRules?.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(NovelPatch other) {
    _$v = other as _$NovelPatch;
  }

  @override
  void update(void Function(NovelPatchBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  NovelPatch build() => _build();

  _$NovelPatch _build() {
    _$NovelPatch _$result;
    try {
      _$result = _$v ??
          _$NovelPatch._(
            arcs: _arcs?.build(),
            content: _content?.build(),
            premise: premise,
            styleGuide: styleGuide,
            title: title,
            worldRules: _worldRules?.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'arcs';
        _arcs?.build();
        _$failedField = 'content';
        _content?.build();

        _$failedField = 'worldRules';
        _worldRules?.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'NovelPatch', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
