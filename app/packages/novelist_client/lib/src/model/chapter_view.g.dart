// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'chapter_view.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ChapterView extends ChapterView {
  @override
  final String id;
  @override
  final int ordinal;
  @override
  final String outline;
  @override
  final BuiltList<SceneSummary> scenes;
  @override
  final String summary;
  @override
  final bool? summaryStale;
  @override
  final String title;
  @override
  final int version;

  factory _$ChapterView([void Function(ChapterViewBuilder)? updates]) =>
      (ChapterViewBuilder()..update(updates))._build();

  _$ChapterView._(
      {required this.id,
      required this.ordinal,
      required this.outline,
      required this.scenes,
      required this.summary,
      this.summaryStale,
      required this.title,
      required this.version})
      : super._();
  @override
  ChapterView rebuild(void Function(ChapterViewBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ChapterViewBuilder toBuilder() => ChapterViewBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ChapterView &&
        id == other.id &&
        ordinal == other.ordinal &&
        outline == other.outline &&
        scenes == other.scenes &&
        summary == other.summary &&
        summaryStale == other.summaryStale &&
        title == other.title &&
        version == other.version;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, ordinal.hashCode);
    _$hash = $jc(_$hash, outline.hashCode);
    _$hash = $jc(_$hash, scenes.hashCode);
    _$hash = $jc(_$hash, summary.hashCode);
    _$hash = $jc(_$hash, summaryStale.hashCode);
    _$hash = $jc(_$hash, title.hashCode);
    _$hash = $jc(_$hash, version.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ChapterView')
          ..add('id', id)
          ..add('ordinal', ordinal)
          ..add('outline', outline)
          ..add('scenes', scenes)
          ..add('summary', summary)
          ..add('summaryStale', summaryStale)
          ..add('title', title)
          ..add('version', version))
        .toString();
  }
}

class ChapterViewBuilder implements Builder<ChapterView, ChapterViewBuilder> {
  _$ChapterView? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  int? _ordinal;
  int? get ordinal => _$this._ordinal;
  set ordinal(int? ordinal) => _$this._ordinal = ordinal;

  String? _outline;
  String? get outline => _$this._outline;
  set outline(String? outline) => _$this._outline = outline;

  ListBuilder<SceneSummary>? _scenes;
  ListBuilder<SceneSummary> get scenes =>
      _$this._scenes ??= ListBuilder<SceneSummary>();
  set scenes(ListBuilder<SceneSummary>? scenes) => _$this._scenes = scenes;

  String? _summary;
  String? get summary => _$this._summary;
  set summary(String? summary) => _$this._summary = summary;

  bool? _summaryStale;
  bool? get summaryStale => _$this._summaryStale;
  set summaryStale(bool? summaryStale) => _$this._summaryStale = summaryStale;

  String? _title;
  String? get title => _$this._title;
  set title(String? title) => _$this._title = title;

  int? _version;
  int? get version => _$this._version;
  set version(int? version) => _$this._version = version;

  ChapterViewBuilder() {
    ChapterView._defaults(this);
  }

  ChapterViewBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id;
      _ordinal = $v.ordinal;
      _outline = $v.outline;
      _scenes = $v.scenes.toBuilder();
      _summary = $v.summary;
      _summaryStale = $v.summaryStale;
      _title = $v.title;
      _version = $v.version;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ChapterView other) {
    _$v = other as _$ChapterView;
  }

  @override
  void update(void Function(ChapterViewBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ChapterView build() => _build();

  _$ChapterView _build() {
    _$ChapterView _$result;
    try {
      _$result = _$v ??
          _$ChapterView._(
            id: BuiltValueNullFieldError.checkNotNull(id, r'ChapterView', 'id'),
            ordinal: BuiltValueNullFieldError.checkNotNull(
                ordinal, r'ChapterView', 'ordinal'),
            outline: BuiltValueNullFieldError.checkNotNull(
                outline, r'ChapterView', 'outline'),
            scenes: scenes.build(),
            summary: BuiltValueNullFieldError.checkNotNull(
                summary, r'ChapterView', 'summary'),
            summaryStale: summaryStale,
            title: BuiltValueNullFieldError.checkNotNull(
                title, r'ChapterView', 'title'),
            version: BuiltValueNullFieldError.checkNotNull(
                version, r'ChapterView', 'version'),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'scenes';
        scenes.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'ChapterView', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
