// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'novel_view.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const NovelViewLanguageEnum _$novelViewLanguageEnum_en =
    const NovelViewLanguageEnum._('en');
const NovelViewLanguageEnum _$novelViewLanguageEnum_bn =
    const NovelViewLanguageEnum._('bn');

NovelViewLanguageEnum _$novelViewLanguageEnumValueOf(String name) {
  switch (name) {
    case 'en':
      return _$novelViewLanguageEnum_en;
    case 'bn':
      return _$novelViewLanguageEnum_bn;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<NovelViewLanguageEnum> _$novelViewLanguageEnumValues =
    BuiltSet<NovelViewLanguageEnum>(const <NovelViewLanguageEnum>[
  _$novelViewLanguageEnum_en,
  _$novelViewLanguageEnum_bn,
]);

Serializer<NovelViewLanguageEnum> _$novelViewLanguageEnumSerializer =
    _$NovelViewLanguageEnumSerializer();

class _$NovelViewLanguageEnumSerializer
    implements PrimitiveSerializer<NovelViewLanguageEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'en': 'en',
    'bn': 'bn',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'en': 'en',
    'bn': 'bn',
  };

  @override
  final Iterable<Type> types = const <Type>[NovelViewLanguageEnum];
  @override
  final String wireName = 'NovelViewLanguageEnum';

  @override
  Object serialize(Serializers serializers, NovelViewLanguageEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  NovelViewLanguageEnum deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      NovelViewLanguageEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$NovelView extends NovelView {
  @override
  final BuiltList<String> arcs;
  @override
  final ContentProfile content;
  @override
  final String id;
  @override
  final NovelViewLanguageEnum language;
  @override
  final String premise;
  @override
  final String styleGuide;
  @override
  final String title;
  @override
  final int version;
  @override
  final BuiltList<String> worldRules;

  factory _$NovelView([void Function(NovelViewBuilder)? updates]) =>
      (NovelViewBuilder()..update(updates))._build();

  _$NovelView._(
      {required this.arcs,
      required this.content,
      required this.id,
      required this.language,
      required this.premise,
      required this.styleGuide,
      required this.title,
      required this.version,
      required this.worldRules})
      : super._();
  @override
  NovelView rebuild(void Function(NovelViewBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  NovelViewBuilder toBuilder() => NovelViewBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is NovelView &&
        arcs == other.arcs &&
        content == other.content &&
        id == other.id &&
        language == other.language &&
        premise == other.premise &&
        styleGuide == other.styleGuide &&
        title == other.title &&
        version == other.version &&
        worldRules == other.worldRules;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, arcs.hashCode);
    _$hash = $jc(_$hash, content.hashCode);
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, language.hashCode);
    _$hash = $jc(_$hash, premise.hashCode);
    _$hash = $jc(_$hash, styleGuide.hashCode);
    _$hash = $jc(_$hash, title.hashCode);
    _$hash = $jc(_$hash, version.hashCode);
    _$hash = $jc(_$hash, worldRules.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'NovelView')
          ..add('arcs', arcs)
          ..add('content', content)
          ..add('id', id)
          ..add('language', language)
          ..add('premise', premise)
          ..add('styleGuide', styleGuide)
          ..add('title', title)
          ..add('version', version)
          ..add('worldRules', worldRules))
        .toString();
  }
}

class NovelViewBuilder implements Builder<NovelView, NovelViewBuilder> {
  _$NovelView? _$v;

  ListBuilder<String>? _arcs;
  ListBuilder<String> get arcs => _$this._arcs ??= ListBuilder<String>();
  set arcs(ListBuilder<String>? arcs) => _$this._arcs = arcs;

  ContentProfileBuilder? _content;
  ContentProfileBuilder get content =>
      _$this._content ??= ContentProfileBuilder();
  set content(ContentProfileBuilder? content) => _$this._content = content;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  NovelViewLanguageEnum? _language;
  NovelViewLanguageEnum? get language => _$this._language;
  set language(NovelViewLanguageEnum? language) => _$this._language = language;

  String? _premise;
  String? get premise => _$this._premise;
  set premise(String? premise) => _$this._premise = premise;

  String? _styleGuide;
  String? get styleGuide => _$this._styleGuide;
  set styleGuide(String? styleGuide) => _$this._styleGuide = styleGuide;

  String? _title;
  String? get title => _$this._title;
  set title(String? title) => _$this._title = title;

  int? _version;
  int? get version => _$this._version;
  set version(int? version) => _$this._version = version;

  ListBuilder<String>? _worldRules;
  ListBuilder<String> get worldRules =>
      _$this._worldRules ??= ListBuilder<String>();
  set worldRules(ListBuilder<String>? worldRules) =>
      _$this._worldRules = worldRules;

  NovelViewBuilder() {
    NovelView._defaults(this);
  }

  NovelViewBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _arcs = $v.arcs.toBuilder();
      _content = $v.content.toBuilder();
      _id = $v.id;
      _language = $v.language;
      _premise = $v.premise;
      _styleGuide = $v.styleGuide;
      _title = $v.title;
      _version = $v.version;
      _worldRules = $v.worldRules.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(NovelView other) {
    _$v = other as _$NovelView;
  }

  @override
  void update(void Function(NovelViewBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  NovelView build() => _build();

  _$NovelView _build() {
    _$NovelView _$result;
    try {
      _$result = _$v ??
          _$NovelView._(
            arcs: arcs.build(),
            content: content.build(),
            id: BuiltValueNullFieldError.checkNotNull(id, r'NovelView', 'id'),
            language: BuiltValueNullFieldError.checkNotNull(
                language, r'NovelView', 'language'),
            premise: BuiltValueNullFieldError.checkNotNull(
                premise, r'NovelView', 'premise'),
            styleGuide: BuiltValueNullFieldError.checkNotNull(
                styleGuide, r'NovelView', 'styleGuide'),
            title: BuiltValueNullFieldError.checkNotNull(
                title, r'NovelView', 'title'),
            version: BuiltValueNullFieldError.checkNotNull(
                version, r'NovelView', 'version'),
            worldRules: worldRules.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'arcs';
        arcs.build();
        _$failedField = 'content';
        content.build();

        _$failedField = 'worldRules';
        worldRules.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'NovelView', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
